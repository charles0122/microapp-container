package com.microapp.sdk.storage

import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.await
import kotlinx.coroutines.withContext
import org.w3c.dom.Window
import org.w3c.dom.get
import kotlinx.browser.localStorage

/**
 * JavaScript localStorage implementation of StorageManager
 */
@OptIn(ExperimentalJsExportApi::class)
@JsExport
actual class StorageManager actual constructor(private val appletId: String) {
    
    actual suspend fun setString(key: String, value: String) = withContext(Dispatchers.Main) {
        localStorage.setItem("${appletId}_$key", value)
    }
    
    actual suspend fun getString(key: String): String? = withContext(Dispatchers.Main) {
        localStorage.getItem("${appletId}_$key")
    }
    
    actual suspend fun setInt(key: String, value: Int) = withContext(Dispatchers.Main) {
        localStorage.setItem("${appletId}_$key", value.toString())
    }
    
    actual suspend fun getInt(key: String): Int? = withContext(Dispatchers.Main) {
        localStorage.getItem("${appletId}_$key")?.toIntOrNull()
    }
    
    actual suspend fun setBoolean(key: String, value: Boolean) = withContext(Dispatchers.Main) {
        localStorage.setItem("${appletId}_$key", value.toString())
    }
    
    actual suspend fun getBoolean(key: String): Boolean? = withContext(Dispatchers.Main) {
        localStorage.getItem("${appletId}_$key")?.toBooleanStrictOrNull()
    }
    
    actual suspend fun setLong(key: String, value: Long) = withContext(Dispatchers.Main) {
        localStorage.setItem("${appletId}_$key", value.toString())
    }
    
    actual suspend fun getLong(key: String): Long? = withContext(Dispatchers.Main) {
        localStorage.getItem("${appletId}_$key")?.toLongOrNull()
    }
    
    actual suspend fun setDouble(key: String, value: Double) = withContext(Dispatchers.Main) {
        localStorage.setItem("${appletId}_$key", value.toString())
    }
    
    actual suspend fun getDouble(key: String): Double? = withContext(Dispatchers.Main) {
        localStorage.getItem("${appletId}_$key")?.toDoubleOrNull()
    }
    
    actual suspend fun remove(key: String) = withContext(Dispatchers.Main) {
        localStorage.removeItem("${appletId}_$key")
    }
    
    actual suspend fun clear() = withContext(Dispatchers.Main) {
        val keysToRemove = mutableListOf<String>()
        for (i in 0 until localStorage.length) {
            val key = localStorage.key(i)
            if (key?.startsWith("${appletId}_") == true) {
                keysToRemove.add(key)
            }
        }
        keysToRemove.forEach { localStorage.removeItem(it) }
    }
    
    actual suspend fun getAllKeys(): List<String> = withContext(Dispatchers.Main) {
        val keys = mutableListOf<String>()
        for (i in 0 until localStorage.length) {
            val key = localStorage.key(i)
            if (key?.startsWith("${appletId}_") == true) {
                keys.add(key.removePrefix("${appletId}_"))
            }
        }
        keys
    }
}
