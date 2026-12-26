package ir.misan.lifeos.personal_life_os

import android.app.Activity
import android.os.Handler
import android.os.Looper
import androidx.activity.ComponentActivity
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import ir.cafebazaar.poolakey.Connection
import ir.cafebazaar.poolakey.Payment
import ir.cafebazaar.poolakey.config.PaymentConfiguration
import ir.cafebazaar.poolakey.config.SecurityCheck
import ir.cafebazaar.poolakey.entity.PurchaseInfo
import ir.cafebazaar.poolakey.entity.PurchaseState
import ir.cafebazaar.poolakey.exception.BazaarNotFoundException
import ir.cafebazaar.poolakey.exception.BazaarNotSupportedException
import ir.cafebazaar.poolakey.exception.DisconnectException
import ir.cafebazaar.poolakey.exception.IAPNotSupportedException
import ir.cafebazaar.poolakey.exception.PurchaseHijackedException
import ir.cafebazaar.poolakey.exception.SubsNotSupportedException
import ir.cafebazaar.poolakey.request.PurchaseRequest
import java.util.concurrent.atomic.AtomicBoolean

/**
 * Cafe Bazaar billing via Poolakey 2.3.0 (official
 * cafebazaar/Poolakey), bazaar flavor ONLY — this file lives in
 * `src/bazaar`, and the Poolakey dependency is
 * `bazaarImplementation`, so dev/myket/play artifacts contain no
 * Poolakey code at all.
 *
 * Plans (owner order 2026-12-26): exactly three Bazaar
 * subscriptions — `premium_monthly` (149,000 Toman),
 * `premium_six_months` (590,000 Toman) and `premium_yearly`
 * (990,000 Toman). No lifetime plan.
 *
 * Security: [SecurityCheck.Enable] with the panel RSA public key
 * (injected via -PbillingRsaPublicKey, guarded non-blank by
 * [BillingChannel]) makes Poolakey verify every purchase/query
 * signature locally; a forged receipt surfaces as
 * [PurchaseHijackedException] and is mapped to
 * `verification_failed`, never to success.
 *
 * Expiry: Bazaar's [PurchaseInfo] carries no expiry, so success
 * maps send `expiresAtMillis = purchaseTime + plan period`
 * (30/182/365 days). Dart re-verifies against the store on launch /
 * paywall open, so a renewal (new purchaseTime) extends it and a
 * lapsed subscription stops being returned by restore.
 */
object StoreBillingImpl : StoreBilling {

    private data class Plan(val periodDays: Long, val fallbackPriceToman: Long)

    private val plans = mapOf(
        "premium_monthly" to Plan(periodDays = 30, fallbackPriceToman = 149_000),
        "premium_six_months" to Plan(periodDays = 182, fallbackPriceToman = 590_000),
        "premium_yearly" to Plan(periodDays = 365, fallbackPriceToman = 990_000),
    )

    private val mainHandler = Handler(Looper.getMainLooper())

    // Connection state; only touched on the main thread (method
    // channel calls arrive there, Poolakey callbacks are posted
    // there below).
    private var payment: Payment? = null
    private var connection: Connection? = null
    private var connected = false
    private var connecting = false
    private val pending = mutableListOf<(Boolean, Throwable?) -> Unit>()

    /** Answers a MethodChannel result exactly once, on main. */
    private class OnceResult(private val result: MethodChannel.Result) {
        private val done = AtomicBoolean(false)
        private val handler = Handler(Looper.getMainLooper())

        fun success(value: Any?) {
            if (done.compareAndSet(false, true)) {
                handler.post { result.success(value) }
            }
        }

        fun error(code: String, message: String?) {
            if (done.compareAndSet(false, true)) {
                handler.post { result.error(code, message, null) }
            }
        }
    }

    override fun handle(
        activity: Activity,
        call: MethodCall,
        result: MethodChannel.Result,
    ) {
        val once = OnceResult(result)
        when (call.method) {
            "queryProducts" -> queryProducts(activity, call, once)
            "purchase" -> purchase(activity, call, once)
            "restore" -> restore(activity, once)
            else -> once.error("not_configured", "Unknown billing method.")
        }
    }

    // --- connection -------------------------------------------------

    private fun withPayment(
        activity: Activity,
        once: OnceResult,
        op: (Payment) -> Unit,
    ) {
        val existing = payment
        if (connected && existing != null) {
            op(existing)
            return
        }
        pending.add { ok, error ->
            val ready = payment
            if (ok && ready != null) {
                op(ready)
            } else {
                once.error(
                    "store_unavailable",
                    "Could not connect to Cafe Bazaar billing: " +
                        (error?.message ?: error?.javaClass?.simpleName ?: "unknown"),
                )
            }
        }
        if (connecting) return
        connecting = true
        val created = existing ?: Payment(
            context = activity.applicationContext,
            config = PaymentConfiguration(
                localSecurityCheck = SecurityCheck.Enable(
                    rsaPublicKey = BuildConfig.BILLING_RSA_PUBLIC_KEY.trim(),
                ),
                shouldSupportSubscription = true,
            ),
        ).also { payment = it }
        connection = created.connect {
            connectionSucceed {
                mainHandler.post { flushPending(ok = true, error = null) }
            }
            connectionFailed { throwable ->
                mainHandler.post { flushPending(ok = false, error = throwable) }
            }
            disconnected {
                mainHandler.post {
                    connected = false
                    connecting = false
                }
            }
        }
    }

    private fun flushPending(ok: Boolean, error: Throwable?) {
        connecting = false
        connected = ok
        val callbacks = pending.toList()
        pending.clear()
        callbacks.forEach { it(ok, error) }
    }

    // --- operations -------------------------------------------------

    private fun queryProducts(activity: Activity, call: MethodCall, once: OnceResult) {
        val requested = call.argument<List<String>>("skus")
            ?.filter { it in plans }
            ?.takeIf { it.isNotEmpty() }
            ?: plans.keys.toList()
        withPayment(activity, once) { payment ->
            payment.getSubscriptionSkuDetails(requested) {
                getSkuDetailsSucceed { details ->
                    val products = details
                        .filter { it.sku in plans }
                        .map { detail ->
                            mapOf(
                                "sku" to detail.sku,
                                "priceToman" to (
                                    parsePriceToman(detail.price)
                                        ?: plans.getValue(detail.sku).fallbackPriceToman
                                    ),
                                "title" to detail.title,
                            )
                        }
                    once.success(products)
                }
                getSkuDetailsFailed { throwable ->
                    once.error(errorCode(throwable), throwable.message)
                }
            }
        }
    }

    private fun purchase(activity: Activity, call: MethodCall, once: OnceResult) {
        val sku = call.argument<String>("sku")
        if (sku == null || sku !in plans) {
            once.error("verification_failed", "Unknown premium plan: $sku")
            return
        }
        val componentActivity = activity as? ComponentActivity
        if (componentActivity == null) {
            // MainActivity is a FlutterFragmentActivity (a
            // ComponentActivity), so this is unreachable in the
            // shipped app; fail honestly rather than crash.
            once.error(
                "store_unavailable",
                "Billing needs a ComponentActivity host.",
            )
            return
        }
        withPayment(activity, once) { payment ->
            payment.subscribeProduct(
                registry = componentActivity.activityResultRegistry,
                request = PurchaseRequest(
                    productId = sku,
                    payload = "lifeos-premium:$sku",
                ),
            ) {
                purchaseSucceed { info ->
                    if (info.productId != sku ||
                        info.purchaseState != PurchaseState.PURCHASED
                    ) {
                        once.error(
                            "verification_failed",
                            "Bazaar returned a purchase that does not " +
                                "match the requested plan.",
                        )
                    } else {
                        once.success(purchaseMap(info))
                    }
                }
                purchaseCanceled {
                    once.error("user_cancelled", "Purchase cancelled by user.")
                }
                purchaseFailed { throwable ->
                    once.error(errorCode(throwable), throwable.message)
                }
                failedToBeginFlow { throwable ->
                    once.error(errorCode(throwable), throwable.message)
                }
            }
        }
    }

    private fun restore(activity: Activity, once: OnceResult) {
        withPayment(activity, once) { payment ->
            payment.getSubscribedProducts {
                querySucceed { purchases ->
                    // Strongest active subscription wins
                    // (yearly > six-month > monthly), newest
                    // first on ties.
                    val best = purchases
                        .filter {
                            it.productId in plans &&
                                it.purchaseState == PurchaseState.PURCHASED
                        }
                        .sortedWith(
                            compareByDescending<PurchaseInfo> {
                                plans.getValue(it.productId).periodDays
                            }.thenByDescending { it.purchaseTime },
                        )
                        .firstOrNull()
                    once.success(best?.let { purchaseMap(it) })
                }
                queryFailed { throwable ->
                    once.error(errorCode(throwable), throwable.message)
                }
            }
        }
    }

    // --- helpers ----------------------------------------------------

    private fun purchaseMap(info: PurchaseInfo): Map<String, Any?> {
        val plan = plans.getValue(info.productId)
        val periodMillis = plan.periodDays * 24L * 60L * 60L * 1000L
        return mapOf(
            "sku" to info.productId,
            "kind" to "subscription",
            "expiresAtMillis" to info.purchaseTime + periodMillis,
            "orderId" to info.orderId,
        )
    }

    private fun errorCode(throwable: Throwable): String = when (throwable) {
        is PurchaseHijackedException -> "verification_failed"
        is BazaarNotFoundException,
        is BazaarNotSupportedException,
        is DisconnectException,
        is SubsNotSupportedException,
        is IAPNotSupportedException,
        -> "store_unavailable"
        else -> "store_unavailable"
    }

    /**
     * Parses Bazaar's price string to Toman. The string may use
     * Persian/Arabic digits, thousands separators (`,` / `٬`),
     * and a تومان or ریال suffix (Rial amounts are divided by
     * 10). Returns null when no digits are present so the caller
     * falls back to the plan's approved price.
     */
    internal fun parsePriceToman(raw: String?): Long? {
        if (raw.isNullOrBlank()) return null
        val normalized = buildString {
            for (ch in raw) {
                append(
                    when (ch) {
                        in '۰'..'۹' -> '0' + (ch - '۰')
                        in '٠'..'٩' -> '0' + (ch - '٠')
                        else -> ch
                    },
                )
            }
        }
        val digits = normalized.filter { it.isDigit() }
        if (digits.isEmpty()) return null
        val value = digits.toLongOrNull() ?: return null
        if (value <= 0) return null
        return if (raw.contains("ریال")) value / 10 else value
    }
}
