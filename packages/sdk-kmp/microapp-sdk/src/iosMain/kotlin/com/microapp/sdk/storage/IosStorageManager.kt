package com.microapp.sdk.storage

import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.withContext
import platform.Foundation.NSUserDefaults

/**
 * iOS NSUserDefaults implementation of StorageManager
 */
actual class StorageManager actual constructor(private val appletId: String) {
    
    private val defaults = NSUserDefaults.standardUserDefaults
    
    actual suspend fun setString(key: String, value: String) = withContext(Dispatchers.IO) {
        defaults.setObject(value, forKey = "${appletId}_$key")
        defaults.synchronize()
    }
    
    actual suspend fun getString(key: String): String? = withContext(Dispatchers.IO) {
        defaults.stringForKey("${appletId}_$key")
    }
    
    actual suspend fun setInt(key: String, value: Int) = withContext(Dispatchers.IO) {
        defaults.setInteger(value.toLong(), forKey = "${appletId}_$key")
        defaults.synchronize()
    }
    
    actual suspend fun getInt(key: String): Int? = withContext(Dispatchers.IO) {
        if (defaults.objectForKey("${appletId}_$key") != null) {
            defaults.integerForKey("${appletId}_$key").toInt()
        } else {
            null
        }
    }
    
    actual suspend fun setBoolean(key: String, value: Boolean) = withContext(Dispatchers.IO) {
        defaults.setBool(value, forKey = "${appletId}_$key")
        defaults.synchronize()
    }
    
    actual suspend fun getBoolean(key: String): Boolean? = withContext(Dispatchers.IO) {
        if (defaults.objectForKey("${appletId}_$key") != null) {
            defaults.boolForKey("${appletId}_$key")
        } else {
            null
        }
    }
    
    actual suspend fun setLong(key: String, value: Long) = withContext(Dispatchers.IO) {
        defaults.setInteger(value, forKey = "${appletId}_$key")
        defaults.synchronize()
    }
    
    actual suspend fun getLong(key: String): Long? = withContext(Dispatchers.IO) {
        if (defaults.objectForKey("${appletId}_$key") != null) {
            defaults.integerForKey("${appletId}_$key")
        } else {
            null
        }
    }
    
    actual suspend fun setDouble(key: String, value: Double) = withContext(Dispatchers.IO) {
        defaults.setDouble(value, forKey = "${appletId}_$key")
        defaults.synchronize()
    }
    
    actual suspend fun getDouble(key: String): Double? = withContext(Dispatchers.IO) {
        if (defaults.objectForKey("${appletId}_$key") != null) {
            defaults.doubleForKey("${appletId}_$key")
        } else {
            null
        }
    }
    
    actual suspend fun remove(key: String) = withContext(Dispatchers.IO) {
        defaults.removeObjectForKey("${appletId}_$key")
        defaults.synchronize()
    }
    
    actual suspend fun clear() = withContext(Dispatchers.IO) {
        // Remove all keys with this applet prefix
        val keys = defaults.dictionaryRepresentation().keys.filter {
            it.startsWith("${appletId}_")
        }
        keys.forEach { key ->
            defaults.removeObjectForKey(key)
        }
        defaults.synchronize()
    }
    
    actual suspend fun getAllKeys(): List<String> = withContext(Dispatchers.IO) {
        defaults.dictionaryRepresentation().keys
            .filter { it.startsWith("${appletId}_") }
            .map { it.removePrefix("${appletId}_") }
    }
}
