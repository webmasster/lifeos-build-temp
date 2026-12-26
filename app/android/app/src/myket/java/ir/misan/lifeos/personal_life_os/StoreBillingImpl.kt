package ir.misan.lifeos.personal_life_os

import android.app.Activity
import android.os.Handler
import android.os.Looper
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import ir.myket.billingclient.IabHelper
import ir.myket.billingclient.util.IabResult
import ir.myket.billingclient.util.Purchase
import java.util.UUID
import java.util.concurrent.atomic.AtomicBoolean

/**
 * Myket billing via the official Myket Billing Client SDK 2.3
 * (ir.myket:billing, myket.ir/docs), myket flavor ONLY — this file
 * lives in `src/myket` and the SDK is `myketImplementation`, so
 * dev/bazaar/play artifacts contain no Myket code. Payment goes
 * only through Myket's own in-app payment; no external gateway /
 * Enamad is involved (owner order 2026-12-26).
 *
 * Myket has NO auto-renewing subscriptions (official docs, checked
 * 2026-12-26), so the three plans are timed-access consumable
 * products — `premium_monthly` 149,000 Toman / 30 days,
 * `premium_six_months` 590,000 / 182 days, `premium_yearly`
 * 990,000 / 365 days — with app-managed expiry:
 *  - purchase: verify (SDK RSA signature check with the panel
 *    public key + sku/state/developer-payload match), consume the
 *    product so it can be bought again after expiry, then return
 *    `expiresAtMillis = purchaseTime + plan period`. Anchoring to
 *    purchaseTime makes re-delivery idempotent: the same purchase
 *    can never extend access twice.
 *  - restore: an unconsumed purchase still in inventory (e.g. the
 *    app died between payment and consume) is returned with the
 *    same purchaseTime-anchored expiry and consumed. A consumed
 *    pass is gone from Myket inventory by design; the signed
 *    on-device license record is its proof until expiry, and a
 *    null restore never clears an active cached pass (Dart side).
 *  - If consume fails after a verified purchase, the purchase is
 *    still returned (the user paid); restore retries the consume
 *    on next launch/paywall open.
 *
 * The RSA public key comes from the Myket developer panel and is
 * injected at build time (-PbillingRsaPublicKey, GitHub secret
 * MYKET_RSA_PUBLIC_KEY); BillingChannel refuses to run with a
 * blank key, so keyless builds stay honestly `not_configured`.
 * The key is never committed to source.
 */
object StoreBillingImpl : StoreBilling {

    private data class Plan(val periodDays: Long, val fallbackPriceToman: Long)

    private val plans = mapOf(
        "premium_monthly" to Plan(periodDays = 30, fallbackPriceToman = 149_000),
        "premium_six_months" to Plan(periodDays = 182, fallbackPriceToman = 590_000),
        "premium_yearly" to Plan(periodDays = 365, fallbackPriceToman = 990_000),
    )

    private const val PAYLOAD_PREFIX = "lifeos-premium:"

    // IabHelper response code for a user-cancelled purchase sheet
    // (classic IAB BILLING_RESPONSE_RESULT_USER_CANCELED).
    private const val RESPONSE_USER_CANCELED = 1

    private val mainHandler = Handler(Looper.getMainLooper())

    // Helper state; only touched on the main thread (method channel
    // calls arrive there, SDK callbacks are posted there below).
    private var helper: IabHelper? = null
    private var setupDone = false
    private var settingUp = false
    private val pending = mutableListOf<(Boolean, String?) -> Unit>()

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

    // --- setup ------------------------------------------------------

    private fun withHelper(
        activity: Activity,
        once: OnceResult,
        op: (IabHelper) -> Unit,
    ) {
        val existing = helper
        if (setupDone && existing != null) {
            op(existing)
            return
        }
        pending.add { ok, message ->
            val ready = helper
            if (ok && ready != null) {
                op(ready)
            } else {
                once.error(
                    "store_unavailable",
                    "Could not connect to Myket billing: " +
                        (message ?: "unknown"),
                )
            }
        }
        if (settingUp) return
        settingUp = true
        val created = existing ?: IabHelper(
            activity.applicationContext,
            BuildConfig.BILLING_RSA_PUBLIC_KEY.trim(),
        ).also { helper = it }
        created.startSetup { result ->
            mainHandler.post {
                flushPending(result.isSuccess, result.message)
            }
        }
    }

    private fun flushPending(ok: Boolean, message: String?) {
        settingUp = false
        setupDone = ok
        if (!ok) {
            // Allow a later call to retry setup from scratch.
            helper?.dispose()
            helper = null
        }
        val callbacks = pending.toList()
        pending.clear()
        callbacks.forEach { it(ok, message) }
    }

    // --- operations -------------------------------------------------

    private fun queryProducts(activity: Activity, call: MethodCall, once: OnceResult) {
        val requested = call.argument<List<String>>("skus")
            ?.filter { it in plans }
            ?.takeIf { it.isNotEmpty() }
            ?: plans.keys.toList()
        withHelper(activity, once) { iab ->
            iab.queryInventoryAsync(true, requested) { result, inventory ->
                if (result.isFailure || inventory == null) {
                    once.error(errorCode(result), result.message)
                    return@queryInventoryAsync
                }
                val products = requested.mapNotNull { sku ->
                    val detail = inventory.getSkuDetails(sku)
                        ?: return@mapNotNull null
                    mapOf(
                        "sku" to sku,
                        "priceToman" to (
                            parsePriceToman(detail.price)
                                ?: plans.getValue(sku).fallbackPriceToman
                            ),
                        "title" to detail.title,
                    )
                }
                once.success(products)
            }
        }
    }

    private fun purchase(activity: Activity, call: MethodCall, once: OnceResult) {
        val sku = call.argument<String>("sku")
        if (sku == null || sku !in plans) {
            once.error("verification_failed", "Unknown premium plan: $sku")
            return
        }
        // Unique per attempt; verified on return so a replayed or
        // mismatched receipt can never grant access.
        val payload = PAYLOAD_PREFIX + sku + ":" + UUID.randomUUID()
        withHelper(activity, once) { iab ->
            iab.launchPurchaseFlow(activity, sku, { result, purchase ->
                when {
                    result.isFailure || purchase == null ->
                        once.error(errorCode(result), result.message)
                    !isValidPurchase(purchase, sku, payload) ->
                        once.error(
                            "verification_failed",
                            "Myket returned a purchase that does not " +
                                "match the requested plan.",
                        )
                    else -> consumeThenSucceed(iab, purchase, once)
                }
            }, payload)
        }
    }

    private fun restore(activity: Activity, once: OnceResult) {
        withHelper(activity, once) { iab ->
            iab.queryInventoryAsync(true, plans.keys.toList()) { result, inventory ->
                if (result.isFailure || inventory == null) {
                    once.error(errorCode(result), result.message)
                    return@queryInventoryAsync
                }
                // Unconsumed timed passes only: strongest (latest
                // expiry) wins. Consumed passes are intentionally
                // absent — Dart keeps the active cached license.
                val best = plans.keys
                    .mapNotNull { inventory.getPurchase(it) }
                    .filter { isValidPurchase(it, it.sku, null) }
                    .maxByOrNull { expiryMillis(it) }
                if (best == null) {
                    once.success(null)
                } else {
                    consumeThenSucceed(iab, best, once)
                }
            }
        }
    }

    /**
     * Consumes the timed pass (so it can be bought again after
     * expiry), then returns it. A consume failure does not withhold
     * a verified, paid purchase: restore finds it still in
     * inventory next time and retries, with the same
     * purchaseTime-anchored expiry.
     */
    private fun consumeThenSucceed(
        iab: IabHelper,
        purchase: Purchase,
        once: OnceResult,
    ) {
        iab.consumeAsync(purchase) { _, _ ->
            once.success(purchaseMap(purchase))
        }
    }

    // --- helpers ----------------------------------------------------

    private fun isValidPurchase(
        purchase: Purchase,
        expectedSku: String,
        expectedPayload: String?,
    ): Boolean {
        if (purchase.sku != expectedSku) return false
        // 0 = purchased (official Purchase field table).
        if (purchase.purchaseState != 0) return false
        if (purchase.purchaseTime <= 0) return false
        val payload = purchase.developerPayload ?: return false
        return if (expectedPayload != null) {
            payload == expectedPayload
        } else {
            payload.startsWith(PAYLOAD_PREFIX + expectedSku + ":")
        }
    }

    private fun expiryMillis(purchase: Purchase): Long {
        val plan = plans.getValue(purchase.sku)
        return purchase.purchaseTime +
            plan.periodDays * 24L * 60L * 60L * 1000L
    }

    private fun purchaseMap(purchase: Purchase): Map<String, Any?> = mapOf(
        "sku" to purchase.sku,
        "kind" to "periodicPass",
        "expiresAtMillis" to expiryMillis(purchase),
        "orderId" to purchase.orderId,
    )

    private fun errorCode(result: IabResult): String =
        if (result.response == RESPONSE_USER_CANCELED) {
            "user_cancelled"
        } else {
            "store_unavailable"
        }

    /**
     * Parses Myket's price string to Toman. The string may use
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
