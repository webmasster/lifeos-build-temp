package ir.misan.lifeos.personal_life_os

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.app.Service
import android.content.Context
import android.content.Intent
import android.media.AudioAttributes
import android.media.MediaPlayer
import android.media.RingtoneManager
import android.net.Uri
import android.content.pm.ServiceInfo
import android.os.Build
import android.os.IBinder
import androidx.core.app.NotificationCompat

/**
 * Foreground service that plays the focus-alarm sound in a loop
 * (Phase 2, F-00).
 *
 * Why a service, not just the notification sound: a notification
 * channel sound is muted when the phone is silent. The alarm must
 * ring on a silent phone, so the sound is played here on the ALARM
 * audio stream ([AudioAttributes.USAGE_ALARM]), which bypasses
 * silent/vibrate mode.
 *
 * Started by [MainActivity]'s `ir.misan.lifeos/alarm` MethodChannel
 * when the ringing page opens (via fullScreenIntent, a notification
 * tap, or the in-app ticker). Stopped by the same channel
 * (dismiss / snooze / page closed) or from the service
 * notification's own "stop" action.
 *
 * Sound choice (signed Phase 1 decision #4): "chime" loops the
 * bundled `res/raw/alarm_chime.ogg`; "ringing" loops the device's
 * own alarm tone. Any failure falls back to the system alarm tone,
 * then to silence — never a crash.
 *
 * Foreground-service type (reviewed Phase 1.6, Android 14+ rules):
 * `mediaPlayback` is kept. It is the documented type for
 * continuing audio playback from the background, has no runtime
 * prerequisite, and matches exactly what this service does (loop
 * a tone until dismissed). The alternatives are worse:
 * `specialUse` (API 34+) needs a subtype property in the manifest
 * plus a store declaration/justification and buys nothing;
 * `shortService` is capped at ~3 minutes, shorter than a user may
 * take to dismiss an alarm; `systemExempted` is for system apps.
 * Android 14+ also requires the type to be passed to
 * `startForeground()` at runtime when the manifest declares one
 * (an untyped call can throw MissingForegroundServiceTypeException
 * when targeting API 34+), so the typed platform overload is used
 * on API 29+ and the plain overload below that — safe if minSdk
 * later drops to 24/26, with no androidx version dependency. The
 * matching
 * `FOREGROUND_SERVICE_MEDIA_PLAYBACK` permission is declared in
 * the manifest (ignored below API 34).
 *
 * NOT proven on a real device (no device in this VM): the loop,
 * the silent-mode bypass, and the foreground-service start are all
 * untested until the user runs the Phase 2 device checklist.
 */
class AlarmRingingService : Service() {

    private var player: MediaPlayer? = null

    override fun onBind(intent: Intent?): IBinder? = null

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        if (intent?.action == ACTION_STOP) {
            stopSelf()
            return START_NOT_STICKY
        }
        val sound = intent?.getStringExtra(EXTRA_SOUND) ?: "chime"
        // Foreground first (Android 12+ kills a service that does
        // not call startForeground within ~5s of start). Typed on
        // API 29+ (see the class doc): with targetSdk 36 an untyped
        // call is not enough on Android 14+.
        try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                startForeground(
                    NOTIFICATION_ID,
                    buildNotification(),
                    ServiceInfo.FOREGROUND_SERVICE_TYPE_MEDIA_PLAYBACK,
                )
            } else {
                startForeground(NOTIFICATION_ID, buildNotification())
            }
        } catch (_: Exception) {
            // Foreground promotion refused (e.g. background-start
            // restriction): still try to ring; the alarm
            // notification + ringing page remain visible, and the
            // system will stop this service on its own schedule.
        }
        startLoop(sound)
        return START_NOT_STICKY
    }

    override fun onDestroy() {
        stopPlayer()
        super.onDestroy()
    }

    private fun buildNotification(): Notification {
        val nm = getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val channel = NotificationChannel(
                CHANNEL_ID,
                "زنگ تمرکز",
                NotificationManager.IMPORTANCE_HIGH,
            )
            nm.createNotificationChannel(channel)
        }
        val stopIntent = Intent(this, AlarmRingingService::class.java).apply {
            action = ACTION_STOP
        }
        val stopPending = PendingIntent.getService(
            this, 0, stopIntent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )
        val openIntent = packageManager.getLaunchIntentForPackage(packageName)?.apply {
            addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_SINGLE_TOP)
        }
        val openPending = PendingIntent.getActivity(
            this, 1, openIntent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )
        return NotificationCompat.Builder(this, CHANNEL_ID)
            .setSmallIcon(R.mipmap.ic_launcher)
            .setContentTitle("پایان تمرکز")
            .setContentText("زنگ تمرکز در حال پخش است — برای قطع، برنامه را باز کن.")
            .setContentIntent(openPending)
            .addAction(0, "قطع زنگ", stopPending)
            .setOngoing(true)
            .setCategory(NotificationCompat.CATEGORY_ALARM)
            .build()
    }

    private fun startLoop(sound: String) {
        stopPlayer()
        try {
            val uri: Uri = if (sound == "ringing") {
                RingtoneManager.getDefaultUri(RingtoneManager.TYPE_ALARM)
            } else {
                Uri.parse("android.resource://$packageName/${R.raw.alarm_chime}")
            }
            player = buildLoopingPlayer(uri)
        } catch (_: Exception) {
            // Fall back to the system alarm tone; if that fails too,
            // the service still shows its notification (no crash).
            try {
                player = buildLoopingPlayer(
                    RingtoneManager.getDefaultUri(RingtoneManager.TYPE_ALARM),
                )
            } catch (_: Exception) {
                player = null
            }
        }
    }

    private fun buildLoopingPlayer(uri: Uri): MediaPlayer {
        return MediaPlayer().apply {
            setDataSource(this@AlarmRingingService, uri)
            setAudioAttributes(
                AudioAttributes.Builder()
                    .setUsage(AudioAttributes.USAGE_ALARM)
                    .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
                    .build(),
            )
            isLooping = true
            prepare()
            start()
        }
    }

    private fun stopPlayer() {
        try {
            player?.stop()
        } catch (_: Exception) {
        }
        try {
            player?.release()
        } catch (_: Exception) {
        }
        player = null
    }

    companion object {
        const val ACTION_STOP = "ir.misan.lifeos.alarm.STOP_RINGING"
        const val EXTRA_SOUND = "sound"
        private const val CHANNEL_ID = "alarm_ringing"
        private const val NOTIFICATION_ID = 900002
    }
}
