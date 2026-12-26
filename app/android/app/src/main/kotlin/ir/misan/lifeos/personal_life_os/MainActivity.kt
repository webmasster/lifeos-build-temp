package ir.misan.lifeos.personal_life_os

import android.content.Intent
import android.os.Build
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

/**
 * MethodChannel `ir.misan.lifeos/alarm` (Phase 2, F-00): starts /
 * stops the native [AlarmRingingService], which loops the focus
 * alarm sound on the ALARM audio stream (bypasses silent mode).
 * Called by the ringing page when it opens / closes. Starting
 * from the background is restricted on Android 12+, so a failure
 * there is reported as `false` instead of crashing — the
 * notification + ringing page still show.
 *
 * Track A2: extends [FlutterFragmentActivity] (was FlutterActivity)
 * because local_auth's BiometricPrompt requires a FragmentActivity.
 * Channel registration below is unchanged: ReliabilityChannel,
 * HomeWidgetChannel and the alarm channel all register exactly as
 * before, and onNewIntent still forwards widget taps. The launch
 * themes are AppCompat (styles.xml) per the local_auth_android
 * setup for Android <= 8; minSdk stays 24.
 */
class MainActivity : FlutterFragmentActivity() {

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        // Phase 1.6: exact-alarm / full-screen-intent / battery /
        // autostart status + settings deep links.
        ReliabilityChannel.register(this, flutterEngine)
        // Track A3: home-screen widget summary publish + tap
        // routing (cold start via getInitialTarget, warm start
        // via onNewIntent below).
        HomeWidgetChannel.register(this, flutterEngine)
        // Phase 2 monetization: store billing channel (flavor
        // guarded; honest not_configured until STORE-SETUP.md is
        // completed by the owner).
        BillingChannel.register(this, flutterEngine)
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "ir.misan.lifeos/alarm",
        ).setMethodCallHandler { call, result ->
            when (call.method) {
                "startRinging" -> {
                    val sound = call.argument<String>("sound") ?: "chime"
                    val intent = Intent(this, AlarmRingingService::class.java)
                        .putExtra(AlarmRingingService.EXTRA_SOUND, sound)
                    try {
                        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                            startForegroundService(intent)
                        } else {
                            startService(intent)
                        }
                        result.success(true)
                    } catch (_: Exception) {
                        result.success(false)
                    }
                }
                "stopRinging" -> {
                    stopService(Intent(this, AlarmRingingService::class.java))
                    result.success(true)
                }
                else -> result.notImplemented()
            }
        }
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        // Keep activity.intent current so a later cold-start read
        // never sees a stale launch intent, then forward any
        // home-screen widget tap target to Dart (Track A3).
        // launchMode is singleTop, so widget taps while the app is
        // running arrive here instead of recreating the activity.
        setIntent(intent)
        HomeWidgetChannel.handleNewIntent(intent)
    }
}
