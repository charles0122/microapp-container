package com.microapp.sdk.storage

import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.withContext
import java.util.prefs.Preferences

/**
 * JVM Preferences implementation of StorageManager
 */
actual class StorageManager actual constructor(private val appletId: String) {
    
    private val prefs: Preferences = Preferences.userRoot().node("microapp_$appletId")
    
    actual suspend fun setString(key: String, value: String) = withContext(Dispatchers.IO) {
        prefs.put(key, value)
    }
    
    actual suspend fun getString(key: String): String? = withContext(Dispatchers.IO) {
        prefs.get(key, null)
    }
    
    actual suspend fun setInt(key: String, value: Int) = withContext(Dispatchers.IO) {
        prefs.putInt(key, value)
    }
    
    actual suspend fun getInt(key: String): Int? = withContext(Dispatchers.IO) {
        if (prefs.get(key, null) != null) {
            prefs.getInt(key, 0)
        } else {
            null
        }
    }
    
    actual suspend fun setBoolean(key: String, value: Boolean) = withContext(Dispatchers.IO) {
        prefs.putBoolean(key, value)
    }
    
    actual suspend fun getBoolean(key: String): Boolean? = withContext(Dispatchers.IO) {
        if (prefs.get(key, null) != null) {
            prefs.getBoolean(key, false)
        } else {
            null
        }
    }
    
    actual suspend fun setLong(key: String, value: Long) = withContext(Dispatchers.IO) {
        prefs.putLong(key, value)
    }
    
    actual suspend fun getLong(key: String): Long? = withContext(Dispatchers.IO) {
        if (prefs.get(key, null) != null) {
            prefs.getLong(key, 0L)
        } else {
            null
        }
    }
    
    actual suspend fun setDouble(key: String, value: Double) = withContext(Dispatchers.IO) {
        prefs.putDouble(key, value)
    }
    
    actual suspend fun getDouble(key: String): Double? = withContext(Dispatchers.IO) {
        if (prefs.get(key, null) != null) {
            prefs.getDouble(key, 0.0)
        } else {
            null
        }
    }
    
    actual suspend fun remove(key: String) = withContext(Dispatchers.IO) {
        prefs.remove(key)
    }
    
    actual suspend fun clear() = withContext(Dispatchers.IO) {
        prefs.clear()
    }
    
    actual suspend fun getAllKeys(): List<String> = withContext(Dispatchers.IO) {
        prefs.keys().toList()
    }
}
