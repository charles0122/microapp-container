package com.microapp.sdk.api

/**
 * Storage API interface
 */
interface StorageAPI {
    suspend fun set(key: String, value: String)
    suspend fun get(key: String): String?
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
    suspend fun getInfo(): StorageInfo
}

/**
 * Storage information
 */
data class StorageInfo(
    val keys: List<String>,
    val size: Long,
    val limit: Long
) {
    companion object {
        const val DEFAULT_LIMIT = 10 * 1024 * 1024L // 10MB
    }
}
