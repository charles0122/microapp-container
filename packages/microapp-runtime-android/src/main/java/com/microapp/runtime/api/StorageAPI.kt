package com.microapp.runtime.api

import android.content.Context
import android.content.SharedPreferences

/**
 * 存储 API
 */
class StorageAPI(private val context: Context) {

    companion object {
        private const val PREFS_NAME = "microapp_storage"
        private const val KEY_PREFIX = "mp_"
    }

    private val prefs: SharedPreferences by lazy {
        context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
    }

    /**
     * 同步存储数据
     */
    fun setItem(key: String, value: String) {
        prefs.edit().putString(KEY_PREFIX + key, value).apply()
    }

    /**
     * 同步获取数据
     */
    fun getItem(key: String): String? {
        return prefs.getString(KEY_PREFIX + key, null)
    }

    /**
     * 同步删除数据
     */
    fun removeItem(key: String) {
        prefs.edit().remove(KEY_PREFIX + key).apply()
    }

    /**
     * 清空所有数据
     */
    fun clear() {
        prefs.edit().clear().apply()
    }

    /**
     * 获取所有键
     */
    fun getAllKeys(): List<String> {
        return prefs.all.keys
            .filter { it.startsWith(KEY_PREFIX) }
            .map { it.removePrefix(KEY_PREFIX) }
    }

    /**
     * 异步存储数据
     */
    fun setItemAsync(key: String, value: String, callback: ((Boolean) -> Unit)? = null) {
        callback?.let {
            Thread {
                val result = prefs.edit().putString(KEY_PREFIX + key, value).commit()
                it(result)
            }.start()
        } ?: run {
            setItem(key, value)
        }
    }

    /**
     * 异步获取数据
     */
    fun getItemAsync(key: String, callback: (String?) -> Unit) {
        Thread {
            val result = getItem(key)
            callback(result)
        }.start()
    }
}

/**
 * 本地存储管理器
 */
object StorageManager {
    private val storages = mutableMapOf<String, StorageAPI>()

    fun getStorage(name: String = "default", context: Context): StorageAPI {
        return storages.getOrPut(name) { StorageAPI(context) }
    }
}