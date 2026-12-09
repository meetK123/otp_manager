package com.local.otpmanager.otp_manager

import android.content.ContentValues
import android.content.Context
import android.database.sqlite.SQLiteDatabase
import android.database.sqlite.SQLiteOpenHelper

class NotificationDatabaseHelper(context: Context) :
    SQLiteOpenHelper(context, "otp_manager.db", null, 2) {

    override fun onCreate(db: SQLiteDatabase) {
        db.execSQL(
            """
            CREATE TABLE IF NOT EXISTS notifications (
                id INTEGER PRIMARY KEY AUTOINCREMENT,
                notif_key TEXT,
                package_name TEXT NOT NULL,
                app_name TEXT NOT NULL,
                title TEXT NOT NULL,
                body TEXT NOT NULL,
                category TEXT NOT NULL,
                extracted_code TEXT,
                carrier_name TEXT,
                timestamp_ms INTEGER NOT NULL,
                expires_at_ms INTEGER,
                is_read INTEGER NOT NULL DEFAULT 0,
                is_cleaned INTEGER NOT NULL DEFAULT 0
            )
            """.trimIndent()
        )
        db.execSQL(
            """
            CREATE TABLE IF NOT EXISTS app_rules (
                package_name TEXT PRIMARY KEY,
                rule TEXT NOT NULL,
                updated_at_ms INTEGER NOT NULL
            )
            """.trimIndent()
        )
    }

    override fun onUpgrade(db: SQLiteDatabase, oldVersion: Int, newVersion: Int) {
        onCreate(db)
    }

    fun setAppRule(packageName: String, rule: String) {
        val values = ContentValues().apply {
            put("package_name", packageName)
            put("rule", rule)
            put("updated_at_ms", System.currentTimeMillis())
        }
        writableDatabase.insertWithOnConflict(
            "app_rules",
            null,
            values,
            SQLiteDatabase.CONFLICT_REPLACE
        )
    }

    fun getAppRule(packageName: String): String {
        readableDatabase.rawQuery(
            "SELECT rule FROM app_rules WHERE package_name = ?",
            arrayOf(packageName)
        ).use {
            if (it.moveToFirst()) return it.getString(0)
        }
        return "normal"
    }

    fun getAllAppRules(): Map<String, String> {
        val map = mutableMapOf<String, String>()
        readableDatabase.rawQuery("SELECT package_name, rule FROM app_rules", null).use {
            while (it.moveToNext()) {
                map[it.getString(0)] = it.getString(1)
            }
        }
        return map
    }

    fun insertNotification(
        notifKey: String?,
        packageName: String,
        appName: String,
        title: String,
        body: String,
        category: String,
        extractedCode: String?,
        carrierName: String?,
        timestampMs: Long,
        expiresAtMs: Long?,
        isCleaned: Boolean
    ): Map<String, Any?> {
        val values = ContentValues().apply {
            put("notif_key", notifKey)
            put("package_name", packageName)
            put("app_name", appName)
            put("title", title)
            put("body", body)
            put("category", category)
            put("extracted_code", extractedCode)
            put("carrier_name", carrierName)
            put("timestamp_ms", timestampMs)
            if (expiresAtMs != null) put("expires_at_ms", expiresAtMs) else putNull("expires_at_ms")
            put("is_read", 0)
            put("is_cleaned", if (isCleaned) 1 else 0)
        }
        val id = writableDatabase.insert("notifications", null, values)
        return mapOf(
            "id" to id,
            "notifKey" to notifKey,
            "notificationKey" to notifKey,
            "packageName" to packageName,
            "appName" to appName,
            "title" to title,
            "body" to body,
            "text" to body,
            "category" to category,
            "extractedCode" to extractedCode,
            "carrierName" to carrierName,
            "timestampMs" to timestampMs,
            "timestamp" to timestampMs,
            "expiresAtMs" to expiresAtMs,
            "isRead" to false,
            "isCleaned" to isCleaned
        )
    }

    fun getAllNotifications(): List<Map<String, Any?>> {
        val list = mutableListOf<Map<String, Any?>>()
        val cursor = readableDatabase.rawQuery(
            "SELECT * FROM notifications ORDER BY timestamp_ms DESC LIMIT 500",
            null
        )
        cursor.use {
            while (it.moveToNext()) {
                val expiresIdx = it.getColumnIndexOrThrow("expires_at_ms")
                val body = it.getString(it.getColumnIndexOrThrow("body"))
                val ts = it.getLong(it.getColumnIndexOrThrow("timestamp_ms"))
                val key = it.getString(it.getColumnIndexOrThrow("notif_key"))
                list.add(
                    mapOf(
                        "id" to it.getLong(it.getColumnIndexOrThrow("id")),
                        "notifKey" to key,
                        "notificationKey" to key,
                        "packageName" to it.getString(it.getColumnIndexOrThrow("package_name")),
                        "appName" to it.getString(it.getColumnIndexOrThrow("app_name")),
                        "title" to it.getString(it.getColumnIndexOrThrow("title")),
                        "body" to body,
                        "text" to body,
                        "category" to it.getString(it.getColumnIndexOrThrow("category")),
                        "extractedCode" to it.getString(it.getColumnIndexOrThrow("extracted_code")),
                        "carrierName" to it.getString(it.getColumnIndexOrThrow("carrier_name")),
                        "timestampMs" to ts,
                        "timestamp" to ts,
                        "expiresAtMs" to if (it.isNull(expiresIdx)) null else it.getLong(expiresIdx),
                        "isRead" to (it.getInt(it.getColumnIndexOrThrow("is_read")) == 1),
                        "isCleaned" to (it.getInt(it.getColumnIndexOrThrow("is_cleaned")) == 1)
                    )
                )
            }
        }
        return list
    }

    fun markAsRead(id: Long) {
        val values = ContentValues().apply { put("is_read", 1) }
        writableDatabase.update("notifications", values, "id = ?", arrayOf(id.toString()))
    }

    fun markAsCleaned(id: Long): String? {
        var key: String? = null
        readableDatabase.rawQuery(
            "SELECT notif_key FROM notifications WHERE id = ?",
            arrayOf(id.toString())
        ).use {
            if (it.moveToFirst()) key = it.getString(0)
        }
        val values = ContentValues().apply { put("is_cleaned", 1) }
        writableDatabase.update("notifications", values, "id = ?", arrayOf(id.toString()))
        return key
    }

    fun cleanExpiredOtps(nowMs: Long): List<String> {
        val keys = mutableListOf<String>()
        readableDatabase.rawQuery(
            "SELECT notif_key FROM notifications WHERE category = 'otp' AND is_cleaned = 0 AND expires_at_ms IS NOT NULL AND expires_at_ms <= ?",
            arrayOf(nowMs.toString())
        ).use {
            while (it.moveToNext()) {
                it.getString(0)?.let { k -> keys.add(k) }
            }
        }
        val values = ContentValues().apply { put("is_cleaned", 1) }
        writableDatabase.update(
            "notifications",
            values,
            "category = 'otp' AND is_cleaned = 0 AND expires_at_ms IS NOT NULL AND expires_at_ms <= ?",
            arrayOf(nowMs.toString())
        )
        return keys
    }

    fun cleanAllPromos(): List<String> {
        val keys = mutableListOf<String>()
        readableDatabase.rawQuery(
            "SELECT notif_key FROM notifications WHERE category = 'promo' AND is_cleaned = 0",
            null
        ).use {
            while (it.moveToNext()) {
                it.getString(0)?.let { k -> keys.add(k) }
            }
        }
        val values = ContentValues().apply { put("is_cleaned", 1) }
        writableDatabase.update("notifications", values, "category = 'promo' AND is_cleaned = 0", null)
        return keys
    }

    fun deleteNotification(id: Long) {
        writableDatabase.delete("notifications", "id = ?", arrayOf(id.toString()))
    }

    fun clearAll() {
        writableDatabase.delete("notifications", null, null)
    }
}
