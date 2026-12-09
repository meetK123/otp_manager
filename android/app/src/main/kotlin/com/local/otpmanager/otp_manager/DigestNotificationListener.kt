package com.local.otpmanager.otp_manager

import android.app.Notification
import android.content.ClipData
import android.content.ClipboardManager
import android.content.Context
import android.os.Handler
import android.os.Looper
import android.service.notification.NotificationListenerService
import android.service.notification.StatusBarNotification
import io.flutter.plugin.common.EventChannel
import java.lang.ref.WeakReference

class DigestNotificationListener : NotificationListenerService() {
    private val mainHandler = Handler(Looper.getMainLooper())
    private lateinit var db: NotificationDatabaseHelper
    private lateinit var settings: SettingsStore

    companion object {
        var eventSink: EventChannel.EventSink? = null
        private var instanceRef: WeakReference<DigestNotificationListener>? = null

        fun cancelKeys(keys: List<String>) {
            val service = instanceRef?.get() ?: return
            keys.forEach { key ->
                try {
                    service.cancelNotification(key)
                } catch (_: Exception) {
                }
            }
        }
    }

    override fun onCreate() {
        super.onCreate()
        db = NotificationDatabaseHelper(applicationContext)
        settings = SettingsStore(applicationContext)
        instanceRef = WeakReference(this)
    }

    override fun onDestroy() {
        instanceRef = null
        super.onDestroy()
    }

    override fun onNotificationPosted(sbn: StatusBarNotification?) {
        if (sbn == null || sbn.packageName == packageName || sbn.isOngoing) return

        val extras = sbn.notification.extras
        val title = extras.getCharSequence(Notification.EXTRA_TITLE)?.toString()?.trim() ?: ""
        val bigText = extras.getCharSequence(Notification.EXTRA_BIG_TEXT)?.toString()?.trim()
        val normalText = extras.getCharSequence(Notification.EXTRA_TEXT)?.toString()?.trim()
        val body = (bigText?.takeIf { it.isNotEmpty() } ?: normalText ?: "").trim()

        if (title.isEmpty() && body.isEmpty()) return

        val appName = resolveAppName(sbn.packageName)
        val result = NotificationClassifier.classify(appName, title, body)
        val now = System.currentTimeMillis()
        val expiresAt = if (result.category == "otp") {
            now + settings.otpExpiryMinutes() * 60_000L
        } else {
            null
        }

        if (result.category == "otp" && result.extractedCode != null && settings.isAutoCopyOtp()) {
            mainHandler.post { copyToClipboard(applicationContext, result.extractedCode) }
        }

        val shouldClean = result.category == "promo" && settings.isAutoCleanPromo()
        if (shouldClean) {
            try {
                cancelNotification(sbn.key)
            } catch (_: Exception) {
            }
        }

        val item = db.insertNotification(
            notifKey = sbn.key,
            packageName = sbn.packageName,
            appName = appName,
            title = title,
            body = body,
            category = result.category,
            extractedCode = result.extractedCode,
            carrierName = result.carrierName,
            timestampMs = now,
            expiresAtMs = expiresAt,
            isCleaned = shouldClean
        )

        mainHandler.post { eventSink?.success(item) }
    }

    private fun resolveAppName(pkg: String): String {
        return try {
            val info = packageManager.getApplicationInfo(pkg, 0)
            packageManager.getApplicationLabel(info).toString()
        } catch (_: Exception) {
            pkg.substringAfterLast('.')
        }
    }
}

fun copyToClipboard(context: Context, text: String) {
    val clipboard = context.getSystemService(Context.CLIPBOARD_SERVICE) as ClipboardManager
    clipboard.setPrimaryClip(ClipData.newPlainText("OTP / Tracking", text))
}
