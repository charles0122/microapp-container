package com.microapp.sdk.storage

import android.content.Context
import android.content.SharedPreferences
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.withContext

/**
 * Android SharedPreferences implementation of StorageManager
 */
actual class StorageManager actual constructor(private val appletId: String) {
    
    private val prefs: SharedPreferences by lazy {
        applicationContext.getSharedPreferences(
            "microapp_$appletId",
            Context.MODE_PRIVATE
        )
    }
    
    actual suspend fun setString(key: String, value: String) = withContext(Dispatchers.IO) {
        prefs.edit().putString(key, value).apply()
    }
    
    actual suspend fun getString(key: String): String? = withContext(Dispatchers.IO) {
        prefs.getString(key, null)
    }
    
    actual suspend fun setInt(key: String, value: Int) = withContext(Dispatchers.IO) {
        prefs.edit().putInt(key, value).apply()
    }
    
    actual suspend fun getInt(key: String): Int? = withContext(Dispatchers.IO) {
        if (prefs.contains(key)) prefs.getInt(key, 0) else null
    }
    
    actual suspend fun setBoolean(key: String, value: Boolean) = withContext(Dispatchers.IO) {
        prefs.edit().putBoolean(key, value).apply()
    }
    
    actual suspend fun getBoolean(key: String): Boolean? = withContext(Dispatchers.IO) {
        if (prefs.contains(key)) prefs.getBoolean(key, false) else null
    }
    
    actual suspend fun setLong(key: String, value: Long) = withContext(Dispatchers.IO) {
        prefs.edit().putLong(key, value).apply()
    }
    
    actual suspend fun getLong(key: String): Long? = withContext(Dispatchers.IO) {
        if (prefs.contains(key)) prefs.getLong(key, 0L) else null
    }
    
    actual suspend fun setDouble(key: String, value: Double) = withContext(Dispatchers.IO) {
        prefs.edit().putLong(key, value.toRawBits()).apply()
    }
    
    actual suspend fun getDouble(key: String): Double? = withContext(Dispatchers.IO) {
        if (prefs.contains(key)) {
            Double.fromBits(prefs.getLong(key, 0L))
        } else {
            null
        }
    }
    
    actual suspend fun remove(key: String) = withContext(Dispatchers.IO) {
        prefs.edit().remove(key).apply()
    }
    
    actual suspend fun clear() = withContext(Dispatchers.IO) {
        prefs.edit().clear().apply()
    }
    
    actual suspend fun getAllKeys(): List<String> = withContext(Dispatchers.IO) {
        prefs.all.keys.toList()
    }
    
    companion object {
        lateinit var applicationContext: Context
            private set
    }
}

/**
 * Initialize Android storage with application context
 */
fun initializeAndroidStorage(context: Context) {
    StorageManager.applicationContext = context.applicationContext
}
