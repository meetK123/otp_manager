package com.local.otpmanager.otp_manager

import android.content.ComponentName
import android.content.Intent
import android.provider.Settings
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val methodChannelName = "com.local.otpmanager/notifications"
    private val eventChannelName = "com.local.otpmanager/events"

    private lateinit var db: NotificationDatabaseHelper
    private lateinit var settings: SettingsStore

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        db = NotificationDatabaseHelper(applicationContext)
        settings = SettingsStore(applicationContext)

        EventChannel(flutterEngine.dartExecutor.binaryMessenger, eventChannelName)
            .setStreamHandler(object : EventChannel.StreamHandler {
                override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
                    DigestNotificationListener.eventSink = events
                }

                override fun onCancel(arguments: Any?) {
                    DigestNotificationListener.eventSink = null
                }
            })

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, methodChannelName)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "isListenerEnabled" -> result.success(isListenerEnabled())
                    "openListenerSettings" -> {
                        startActivity(Intent(Settings.ACTION_NOTIFICATION_LISTENER_SETTINGS))
                        result.success(true)
                    }
                    "getNotifications" -> result.success(db.getAllNotifications())
                    "simulateNotification" -> {
                        val appName = call.argument<String>("appName") ?: "Messages"
                        val pkg = call.argument<String>("packageName") ?: "com.local.simulator"
                        val title = call.argument<String>("title") ?: ""
                        val body = call.argument<String>("body") ?: ""
                        val item = handleSimulated(appName, pkg, title, body)
                        result.success(item)
                    }
                    "copyToClipboard" -> {
                        val text = call.argument<String>("text") ?: ""
                        copyToClipboard(applicationContext, text)
                        result.success(true)
                    }
                    "markRead" -> {
                        val id = (call.argument<Number>("id"))?.toLong() ?: -1L
                        db.markAsRead(id)
                        result.success(true)
                    }
                    "cleanNotification" -> {
                        val id = (call.argument<Number>("id"))?.toLong() ?: -1L
                        val key = db.markAsCleaned(id)
                        if (key != null) DigestNotificationListener.cancelKeys(listOf(key))
                        result.success(true)
                    }
                    "cleanExpiredOtps" -> {
                        val keys = db.cleanExpiredOtps(System.currentTimeMillis())
                        DigestNotificationListener.cancelKeys(keys)
                        result.success(keys.size)
                    }
                    "cleanAllPromos" -> {
                        val keys = db.cleanAllPromos()
                        DigestNotificationListener.cancelKeys(keys)
                        result.success(keys.size)
                    }
                    "deleteNotification" -> {
                        val id = (call.argument<Number>("id"))?.toLong() ?: -1L
                        db.deleteNotification(id)
                        result.success(true)
                    }
                    "clearAll" -> {
                        db.clearAll()
                        result.success(true)
                    }
                    "getSettings" -> result.success(settings.getAll())
                    "updateSettings" -> {
                        @Suppress("UNCHECKED_CAST")
                        val map = call.arguments as? Map<String, Any?> ?: emptyMap()
                        settings.update(map)
                        result.success(settings.getAll())
                    }
                    else -> result.notImplemented()
                }
            }
    }

    private fun isListenerEnabled(): Boolean {
        val enabled = Settings.Secure.getString(contentResolver, "enabled_notification_listeners") ?: ""
        val component = ComponentName(this, DigestNotificationListener::class.java).flattenToString()
        return enabled.split(":").any { it.equals(component, ignoreCase = true) }
    }

    private fun handleSimulated(
        appName: String,
        pkg: String,
        title: String,
        body: String
    ): Map<String, Any?> {
        val res = NotificationClassifier.classify(appName, title, body)
        val now = System.currentTimeMillis()
        val expiresAt = if (res.category == "otp") now + settings.otpExpiryMinutes() * 60_000L else null
        if (res.category == "otp" && res.extractedCode != null && settings.isAutoCopyOtp()) {
            copyToClipboard(applicationContext, res.extractedCode)
        }
        val isCleaned = res.category == "promo" && settings.isAutoCleanPromo()
        return db.insertNotification(
            notifKey = null,
            packageName = pkg,
            appName = appName,
            title = title,
            body = body,
            category = res.category,
            extractedCode = res.extractedCode,
            carrierName = res.carrierName,
            timestampMs = now,
            expiresAtMs = expiresAt,
            isCleaned = isCleaned
        )
    }
}
