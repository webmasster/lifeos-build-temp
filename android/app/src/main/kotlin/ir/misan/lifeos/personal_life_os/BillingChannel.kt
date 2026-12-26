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
 * CURRENT STATE — honest stub, blocked on owner: the Bazaar/Myket
 * developer accounts, registered SKUs and RSA public keys do not
 * exist yet (see STORE-SETUP.md at the repo root). Until the
 * per-flavor SDK dependency is added in build.gradle.kts
 * (`bazaarImplementation` Poolakey / `myketImplementation` Myket
 * IAB) and a non-empty RSA key is injected, every call answers
 * `not_configured`. This handler NEVER fabricates a purchase,
 * a price, or a verification result.
 *
 * When wiring the real SDKs, implement inside the matching
 * flavor branch only, verify the receipt signature against
 * [BuildConfig.BILLING_RSA_PUBLIC_KEY] before returning success,
 * and map SDK outcomes onto the error codes above. The flavor
 * mismatch guard below must stay: a bazaar artifact must never
 * sell through Myket or vice versa.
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
                BuildConfig.BILLING_RSA_PUBLIC_KEY.isBlank() -> result.error(
                    "not_configured",
                    "Store RSA public key is not configured in " +
                        "this build. See STORE-SETUP.md.",
                    null,
                )
                else -> when (call.method) {
                    "queryProducts", "purchase", "restore" -> {
                        // TODO(owner-blocked, STORE-SETUP.md):
                        // call Poolakey (bazaar flavor) or the
                        // Myket IAB SDK (myket flavor) here, from
                        // the per-flavor dependency, and verify
                        // the receipt signature with the RSA
                        // public key before any success result.
                        // Until that dependency exists, fail
                        // honestly even if a key was injected.
                        result.error(
                            "not_configured",
                            "Store billing SDK is not wired in " +
                                "this build yet. See STORE-SETUP.md.",
                            null,
                        )
                    }
                    else -> result.notImplemented()
                }
            }
        }
    }
}
