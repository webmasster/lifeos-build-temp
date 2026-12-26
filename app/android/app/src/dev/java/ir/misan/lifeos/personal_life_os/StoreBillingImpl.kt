package ir.misan.lifeos.personal_life_os

import android.app.Activity
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

/**
 * Dev flavor billing: no store, by design. Answers
 * `not_configured` honestly; contains no store SDK code.
 * ([BillingChannel] already refuses dev before delegating; this
 * keeps the per-flavor contract complete.)
 */
object StoreBillingImpl : StoreBilling {
    override fun handle(
        activity: Activity,
        call: MethodCall,
        result: MethodChannel.Result,
    ) {
        result.error(
            "not_configured",
            "Dev flavor has no store billing.",
            null,
        )
    }
}
