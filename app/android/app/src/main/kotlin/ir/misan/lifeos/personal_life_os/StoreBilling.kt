package ir.misan.lifeos.personal_life_os

import android.app.Activity
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

/**
 * Per-flavor store billing backend behind [BillingChannel].
 *
 * Exactly one `StoreBillingImpl` object exists per product flavor,
 * in that flavor's own source set (`src/bazaar`, `src/myket`,
 * `src/dev`, `src/play`), so a store SDK can never ship inside
 * another store's artifact:
 *  - bazaar: real Poolakey (Cafe Bazaar) subscriptions;
 *  - myket: real Myket Billing Client timed passes (no
 *    auto-renewing subscriptions on Myket);
 *  - play / dev: honest `not_configured` stubs.
 *
 * Contract (Dart: lib/core/billing/billing_repository.dart):
 * methods `queryProducts`, `purchase` (+ `sku`), `restore`;
 * success shapes products = list of {sku, priceToman, title},
 * purchase/restore = {sku, kind, expiresAtMillis?, orderId?} or
 * null (restore, nothing owned); error codes `not_configured`,
 * `store_unavailable`, `user_cancelled`, `verification_failed`.
 * An implementation must answer [result] exactly once and must
 * never fabricate a purchase, price, or verification result.
 */
interface StoreBilling {
    fun handle(activity: Activity, call: MethodCall, result: MethodChannel.Result)
}
