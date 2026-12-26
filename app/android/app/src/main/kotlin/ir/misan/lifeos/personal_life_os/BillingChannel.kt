package ir.misan.lifeos.personal_life_os

import android.app.Activity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

/**
 * MethodChannel `ir.misan.lifeos/billing` (Phase 2 monetization).
 *
 * Contract with Dart (`lib/core/billing/billing_repository.dart`):
 * every call carries `store` (the Dart-side flavor from
 * --dart-define=LIFEOS_STORE), `rsaPublicKey` and `skus`.
 * Methods: `queryProducts`, `purchase` (+ `sku`), `restore`.
 * Success shapes: products = list of {sku, priceToman, title};
 * purchase/restore = {sku, kind, expiresAtMillis?, orderId?}
 * or null (restore with no owned purchase). Errors use codes
 * not_configured / store_unavailable / user_cancelled /
 * verification_failed.
 *
 * The actual store work lives in the per-flavor [StoreBillingImpl]
 * (src/bazaar = real Poolakey subscriptions; src/myket = real
 * Myket Billing Client timed passes; src/play, src/dev = honest
 * not_configured stubs), so no store SDK ever ships inside
 * another store's artifact. This handler only enforces the guards
 * that must hold for every flavor before delegating:
 *  - flavor mismatch (a bazaar artifact must never sell through
 *    Myket or vice versa, and a forgotten dart-define fails loudly
 *    instead of selling through the wrong store);
 *  - dev flavor has no store;
 *  - empty RSA public key (builds without the panel key stay
 *    honestly not_configured — never a fake purchase);
 *  - Dart/native RSA keys must be the same key.
 */
object BillingChannel {

    private const val CHANNEL = "ir.misan.lifeos/billing"

    fun register(activity: Activity, flutterEngine: FlutterEngine) {
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            CHANNEL,
        ).setMethodCallHandler { call, result ->
            val requestedStore = call.argument<String>("store")
            val flavor = BuildConfig.FLAVOR
            val nativeKey = BuildConfig.BILLING_RSA_PUBLIC_KEY.trim()
            val dartKey = call.argument<String>("rsaPublicKey")?.trim()
            when {
                requestedStore != flavor -> result.error(
                    "not_configured",
                    "Billing flavor mismatch: artifact is '$flavor' " +
                        "but Dart requested '$requestedStore'. Build " +
                        "with matching --flavor and " +
                        "--dart-define=LIFEOS_STORE.",
                    null,
                )
                flavor == "dev" -> result.error(
                    "not_configured",
                    "Dev flavor has no store billing.",
                    null,
                )
                nativeKey.isBlank() -> result.error(
                    "not_configured",
                    "Store RSA public key is not configured in " +
                        "this build. See STORE-SETUP.md.",
                    null,
                )
                dartKey != nativeKey -> result.error(
                    "not_configured",
                    "Dart and native billing RSA keys differ. Build " +
                        "with matching --dart-define=" +
                        "LIFEOS_BILLING_RSA_PUBLIC_KEY and " +
                        "-PbillingRsaPublicKey.",
                    null,
                )
                else -> when (call.method) {
                    "queryProducts", "purchase", "restore" ->
                        StoreBillingImpl.handle(activity, call, result)
                    else -> result.notImplemented()
                }
            }
        }
    }
}
