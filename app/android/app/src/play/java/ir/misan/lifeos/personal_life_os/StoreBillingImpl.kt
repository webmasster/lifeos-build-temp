package ir.misan.lifeos.personal_life_os

import android.app.Activity
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

/**
 * Play flavor billing: honest stub. Play Billing is not wired
 * yet (GOOGLE-PLAY-READINESS-fa.md), so every call answers
 * `not_configured` — never a fake purchase. This file lives in
 * `src/play` and contains no Bazaar/Poolakey code.
 */
object StoreBillingImpl : StoreBilling {
    override fun handle(
        activity: Activity,
        call: MethodCall,
        result: MethodChannel.Result,
    ) {
        result.error(
            "not_configured",
            "Play Billing is not wired in this build yet.",
            null,
        )
    }
}
