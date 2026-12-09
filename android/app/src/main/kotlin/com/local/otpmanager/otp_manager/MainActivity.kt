package com.local.otpmanager.otp_manager

import android.content.ComponentName
import android.content.Intent
import android.content.pm.PackageManager
import android.graphics.Bitmap
import android.graphics.Canvas
import android.graphics.drawable.BitmapDrawable
import android.graphics.drawable.Drawable
import android.provider.Settings
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel
import java.io.ByteArrayOutputStream
import java.util.concurrent.Executors

class MainActivity : FlutterActivity() {
    private val methodChannelName = "com.local.otpmanager/notifications"
    private val eventChannelName = "com.local.otpmanager/events"
    private val ioExecutor = Executors.newSingleThreadExecutor()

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
                        result.success(handleSimulated(appName, pkg, title, body))
                    }
                    "copyToClipboard" -> {
                        val text = call.argument<String>("text") ?: ""
                        val isOtp = call.argument<Boolean>("isOtp") ?: false
                        if (isOtp) settings.incrementOtpsCopied()
                        copyToClipboard(applicationContext, text)
                        result.success(true)
                    }
                    "dismissNotification" -> {
                        val key = call.argument<String>("key")
                        if (!key.isNullOrEmpty()) DigestNotificationListener.cancelKeys(listOf(key))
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
                        settings.resetOtpsCopied()
                        result.success(true)
                    }
                    "getSettings" -> result.success(settings.getAll())
                    "updateSettings" -> {
                        @Suppress("UNCHECKED_CAST")
                        val map = call.arguments as? Map<String, Any?> ?: emptyMap()
                        settings.update(map)
                        result.success(settings.getAll())
                    }
                    "getAppRules" -> result.success(db.getAllAppRules())
                    "setAppRule" -> {
                        val pkg = call.argument<String>("packageName") ?: ""
                        val rule = call.argument<String>("rule") ?: "normal"
                        if (pkg.isNotEmpty()) db.setAppRule(pkg, rule)
                        result.success(true)
                    }
                    "getInstalledApps" -> {
                        ioExecutor.execute {
                            val apps = loadInstalledApps()
                            runOnUiThread { result.success(apps) }
                        }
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
        val appRule = db.getAppRule(pkg)
        val now = System.currentTimeMillis()
        val expiresAt = if (res.category == "otp") now + settings.otpExpiryMinutes() * 60_000L else null
        if (res.category == "otp" && res.extractedCode != null && settings.isAutoCopyOtp()) {
            settings.incrementOtpsCopied()
            copyToClipboard(applicationContext, res.extractedCode)
        }
        val isCleaned = appRule == "autoclean" || (res.category == "promo" && settings.isAutoCleanPromo())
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

    private fun loadInstalledApps(): List<Map<String, Any?>> {
        val pm = packageManager
        val launchIntent = Intent(Intent.ACTION_MAIN).addCategory(Intent.CATEGORY_LAUNCHER)
        val resolved = pm.queryIntentActivities(launchIntent, PackageManager.MATCH_ALL)
        val seen = HashSet<String>()
        val rules = db.getAllAppRules()
        val apps = mutableListOf<Map<String, Any?>>()

        for (info in resolved) {
            val appInfo = info.activityInfo?.applicationInfo ?: continue
            val pkg = appInfo.packageName
            if (pkg == packageName || !seen.add(pkg)) continue
            val label = pm.getApplicationLabel(appInfo).toString()
            val iconBytes = drawableToPng(pm.getApplicationIcon(appInfo))
            apps.add(
                mapOf(
                    "packageName" to pkg,
                    "appName" to label,
                    "iconBytes" to iconBytes,
                    "rule" to (rules[pkg] ?: "normal")
                )
            )
        }
        apps.sortBy { (it["appName"] as String).lowercase() }
        return apps
    }

    private fun drawableToPng(drawable: Drawable): ByteArray {
        val size = 72
        val bitmap = if (drawable is BitmapDrawable && drawable.bitmap != null) {
            Bitmap.createScaledBitmap(drawable.bitmap, size, size, true)
        } else {
            val bmp = Bitmap.createBitmap(size, size, Bitmap.Config.ARGB_8888)
            val canvas = Canvas(bmp)
            drawable.setBounds(0, 0, size, size)
            drawable.draw(canvas)
            bmp
        }
        val stream = ByteArrayOutputStream()
        bitmap.compress(Bitmap.CompressFormat.PNG, 85, stream)
        return stream.toByteArray()
    }
}
