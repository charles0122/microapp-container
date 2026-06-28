package com.microapp.sdk.bridge

import com.microapp.sdk.logger.Logger
import com.microapp.sdk.storage.StorageManager

/**
 * Storage Bridge - Provides access to persistent storage
 */
class StorageBridge(private val appletId: String) {
    
    private val logger = Logger("StorageBridge[$appletId]")
    private val storageManager = StorageManager(appletId)
    
    suspend fun setString(key: String, value: String) {
        logger.debug("setString: $key")
        storageManager.setString(key, value)
    }
    
    suspend fun getString(key: String): String? {
        logger.debug("getString: $key")
        return storageManager.getString(key)
    }
    
    suspend fun setInt(key: String, value: Int) {
        logger.debug("setInt: $key = $value")
        storageManager.setInt(key, value)
    }
    
    suspend fun getInt(key: String): Int? {
        logger.debug("getInt: $key")
        return storageManager.getInt(key)
    }
    
    suspend fun setBoolean(key: String, value: Boolean) {
        logger.debug("setBoolean: $key = $value")
        storageManager.setBoolean(key, value)
    }
    
    suspend fun getBoolean(key: String): Boolean? {
        logger.debug("getBoolean: $key")
        return storageManager.getBoolean(key)
    }
    
    suspend fun setLong(key: String, value: Long) {
        logger.debug("setLong: $key = $value")
        storageManager.setLong(key, value)
    }
    
    suspend fun getLong(key: String): Long? {
        logger.debug("getLong: $key")
        return storageManager.getLong(key)
    }
    
    suspend fun setDouble(key: String, value: Double) {
        logger.debug("setDouble: $key = $value")
        storageManager.setDouble(key, value)
    }
    
    suspend fun getDouble(key: String): Double? {
        logger.debug("getDouble: $key")
        return storageManager.getDouble(key)
    }
    
    suspend fun remove(key: String) {
        logger.debug("remove: $key")
        storageManager.remove(key)
    }
    
    suspend fun clear() {
        logger.debug("clear all storage")
        storageManager.clear()
    }
    
    suspend fun getAllKeys(): List<String> {
        return storageManager.getAllKeys()
    }
}
