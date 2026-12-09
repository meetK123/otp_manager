package com.local.otpmanager.otp_manager

import android.content.Context

class SettingsStore(context: Context) {
    private val prefs = context.getSharedPreferences("otp_manager_prefs", Context.MODE_PRIVATE)

    fun getAll(): Map<String, Any> = mapOf(
        "autoCopyOtp" to prefs.getBoolean("auto_copy_otp", true),
        "autoCleanExpiredOtp" to prefs.getBoolean("auto_clean_expired_otp", true),
        "autoCleanPromo" to prefs.getBoolean("auto_clean_promo", true),
        "otpExpiryMinutes" to prefs.getInt("otp_expiry_minutes", 3),
        "digestHour" to prefs.getInt("digest_hour", 20),
        "digestMinute" to prefs.getInt("digest_minute", 0),
        "totalOtpsCopied" to prefs.getInt("total_otps_copied", 0),
        "textScale" to prefs.getFloat("text_scale", 1.0f).toDouble()
    )

    fun update(map: Map<String, Any?>) {
        prefs.edit().apply {
            (map["autoCopyOtp"] as? Boolean)?.let { putBoolean("auto_copy_otp", it) }
            (map["autoCleanExpiredOtp"] as? Boolean)?.let { putBoolean("auto_clean_expired_otp", it) }
            (map["autoCleanPromo"] as? Boolean)?.let { putBoolean("auto_clean_promo", it) }
            (map["otpExpiryMinutes"] as? Number)?.let { putInt("otp_expiry_minutes", it.toInt()) }
            (map["digestHour"] as? Number)?.let { putInt("digest_hour", it.toInt()) }
            (map["digestMinute"] as? Number)?.let { putInt("digest_minute", it.toInt()) }
            (map["textScale"] as? Number)?.let { putFloat("text_scale", it.toFloat()) }
        }.apply()
    }

    fun incrementOtpsCopied() {
        val current = prefs.getInt("total_otps_copied", 0)
        prefs.edit().putInt("total_otps_copied", current + 1).apply()
    }

    fun isAutoCopyOtp(): Boolean = prefs.getBoolean("auto_copy_otp", true)
    fun isAutoCleanExpiredOtp(): Boolean = prefs.getBoolean("auto_clean_expired_otp", true)
    fun isAutoCleanPromo(): Boolean = prefs.getBoolean("auto_clean_promo", true)
    fun otpExpiryMinutes(): Int = prefs.getInt("otp_expiry_minutes", 3)
}
