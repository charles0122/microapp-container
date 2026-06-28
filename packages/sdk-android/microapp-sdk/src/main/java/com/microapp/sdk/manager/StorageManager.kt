package com.microapp.sdk.manager

import android.content.Context
import android.content.SharedPreferences
import com.microapp.sdk.util.Logger
import kotlinx.coroutines.sync.Mutex
import kotlinx.coroutines.sync.withLock

object StorageManager {
    private val mutex = Mutex()
    private lateinit var context: Context
    private val preferencesMap = mutableMapOf<String, SharedPreferences>()

    data class StorageInfo(
        val keys: List<String>,
        val currentSize: Long,
        val limitSize: Long
    )

    fun init() {
        Logger.d("StorageManager", "Initializing StorageManager")
    }

    private fun getPreferences(appletId: String): SharedPreferences {
        return preferencesMap.getOrPut(appletId) {
            Logger.d("StorageManager", "Creating SharedPreferences for: $appletId")
            context.getSharedPreferences("microapp_$appletId", Context.MODE_PRIVATE)
        }
    }

    fun set(context: Context, appletId: String, key: String, value: Any?) {
        mutex.blocking {
            val prefs = getPreferences(appletId)
            prefs.edit().apply {
                when (value) {
                    is Int -> putInt(key, value)
                    is Long -> putLong(key, value)
                    is Float -> putFloat(key, value)
                    is Boolean -> putBoolean(key, value)
                    is String -> putString(key, value)
                    is Set<*> -> @Suppress("UNCHECKED_CAST") putStringSet(key, value as Set<String>)
                    is ByteArray -> putString(key, android.util.Base64.encodeToString(value, android.util.Base64.DEFAULT))
                    null -> remove(key)
                    else -> putString(key, value.toString())
                }
                apply()
            }
            Logger.d("StorageManager", "Storage set: $appletId.$key = $value")
        }
    }

    suspend fun <T> get(context: Context, appletId: String, key: String): T? = mutex.withLock {
        val prefs = getPreferences(appletId)

        @Suppress("UNCHECKED_CAST")
        return@withLock when {
            prefs.contains("${key}_int") -> prefs.getInt("${key}_int", 0) as T
            prefs.contains("${key}_long") -> prefs.getLong("${key}_long", 0L) as T
            prefs.contains("${key}_float") -> prefs.getFloat("${key}_float", 0f) as T
            prefs.contains("${key}_boolean") -> prefs.getBoolean("${key}_boolean", false) as T
            prefs.contains("${key}_string") -> prefs.getString("${key}_string", null) as T
            prefs.contains("${key}_stringSet") -> prefs.getStringSet("${key}_stringSet", null) as T
            prefs.contains("${key}_byteArray") -> {
                val encoded = prefs.getString("${key}_byteArray", null)
                encoded?.let { android.util.Base64.decode(it, android.util.Base64.DEFAULT) } as T
            }
            prefs.contains(key) -> prefs.getString(key, null) as T
            else -> null
        }
    }

    fun <T> getSync(context: Context, appletId: String, key: String): T? {
        val prefs = getPreferences(appletId)

        @Suppress("UNCHECKED_CAST")
        return when {
            prefs.contains("${key}_int") -> prefs.getInt("${key}_int", 0) as T
            prefs.contains("${key}_long") -> prefs.getLong("${key}_long", 0L) as T
            prefs.contains("${key}_float") -> prefs.getFloat("${key}_float", 0f) as T
            prefs.contains("${key}_boolean") -> prefs.getBoolean("${key}_boolean", false) as T
            prefs.contains("${key}_string") -> prefs.getString("${key}_string", null) as T
            prefs.contains("${key}_stringSet") -> prefs.getStringSet("${key}_stringSet", null) as T
            prefs.contains("${key}_byteArray") -> {
                val encoded = prefs.getString("${key}_byteArray", null)
                encoded?.let { android.util.Base64.decode(it, android.util.Base64.DEFAULT) } as T
            }
            prefs.contains(key) -> prefs.getString(key, null) as T
            else -> null
        }
    }

    suspend fun remove(appletId: String, key: String) = mutex.withLock {
        val prefs = getPreferences(appletId)
        prefs.edit().apply {
            remove(key)
            remove("${key}_int")
            remove("${key}_long")
            remove("${key}_float")
            remove("${key}_boolean")
            remove("${key}_string")
            remove("${key}_stringSet")
            remove("${key}_byteArray")
            apply()
        }
        Logger.d("StorageManager", "Storage removed: $appletId.$key")
    }

    suspend fun clear(appletId: String) = mutex.withLock {
        val prefs = getPreferences(appletId)
        prefs.edit().clear().apply()
        Logger.d("StorageManager", "Storage cleared: $appletId")
    }

    fun clearSync(appletId: String) {
        val prefs = getPreferences(appletId)
        prefs.edit().clear().apply()
        Logger.d("StorageManager", "Storage cleared: $appletId")
    }

    suspend fun getStorageInfo(appletId: String): StorageInfo = mutex.withLock {
        val prefs = getPreferences(appletId)
        val keys = prefs.all.keys.toList()
        val currentSize = prefs.all.entries.sumOf { entry ->
            when (val value = entry.value) {
                is String -> value.toByteArray().size
                is Set<*> -> value.joinToString().toByteArray().size
                else -> 8
            }
        }.toLong()

        return@withLock StorageInfo(
            keys = keys,
            currentSize = currentSize,
            limitSize = 10 * 1024 * 1024
        )
    }

    fun getStorageInfoSync(appletId: String): StorageInfo {
        val prefs = getPreferences(appletId)
        val keys = prefs.all.keys.toList()
        val currentSize = prefs.all.entries.sumOf { entry ->
            when (val value = entry.value) {
                is String -> value.toByteArray().size
                is Set<*> -> value.joinToString().toByteArray().size
                else -> 8
            }
        }.toLong()

        return StorageInfo(
            keys = keys,
            currentSize = currentSize,
            limitSize = 10 * 1024 * 1024
        )
    }

    suspend fun clearAll() = mutex.withLock {
        Logger.i("StorageManager", "Clearing all storage")
        preferencesMap.keys.toList().forEach { appletId ->
            val prefs = preferencesMap[appletId]
            prefs?.edit()?.clear()?.apply()
        }
        preferencesMap.clear()
    }

    fun setContext(ctx: Context) {
        context = ctx.applicationContext
    }
}