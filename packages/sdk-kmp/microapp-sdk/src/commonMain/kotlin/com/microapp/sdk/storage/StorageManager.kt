package com.microapp.sdk.storage

/**
 * Expect class for platform-specific StorageManager implementation
 */
expect class StorageManager(appletId: String) {
    suspend fun setString(key: String, value: String)
    suspend fun getString(key: String): String?
    suspend fun setInt(key: String, value: Int)
    suspend fun getInt(key: String): Int?
    suspend fun setBoolean(key: String, value: Boolean)
    suspend fun getBoolean(key: String): Boolean?
    suspend fun setLong(key: String, value: Long)
    suspend fun getLong(key: String): Long?
    suspend fun setDouble(key: String, value: Double)
    suspend fun getDouble(key: String): Double?
    suspend fun remove(key: String)
    suspend fun clear()
    suspend fun getAllKeys(): List<String>
}

/**
 * Storage keys helper
 */
object StorageKeys {
    const val USER_TOKEN = "user_token"
    const val USER_INFO = "user_info"
    const val LAST_LOGIN_TIME = "last_login_time"
    const val PREFERENCES = "preferences"
    const val CACHE_DATA = "cache_data"
}
