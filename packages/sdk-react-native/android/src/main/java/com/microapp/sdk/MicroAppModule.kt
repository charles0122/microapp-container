//
//  MicroAppModule.kt
//  MicroAppSDK
//
//  MicroApp Native Module for React Native (Android)
//

package com.microapp.sdk

import android.content.Context
import android.content.SharedPreferences
import android.os.Build
import android.provider.Settings
import android.util.DisplayMetrics
import android.view.WindowManager
import com.facebook.react.bridge.*
import com.facebook.react.module.annotations.ReactModule

@ReactModule(name = MicroAppModule.NAME)
class MicroAppModule(private val reactContext: ReactApplicationContext) : 
    ReactContextBaseJavaModule(reactContext) {
    
    companion object {
        const val NAME = "MicroAppModule"
    }
    
    private var config: WritableMap? = null
    private var currentAppletId: String? = null
    private val preloadCache = mutableSetOf<String>()
    private val storage: MutableMap<String, Any> = mutableMapOf()
    
    private val sharedPreferences: SharedPreferences by lazy {
        reactContext.getSharedPreferences("MicroAppSDK_storage", Context.MODE_PRIVATE)
    }
    
    override fun getName(): String = NAME
    
    private fun loadStorage() {
        storage.clear()
        val allEntries = sharedPreferences.all
        allEntries.forEach { (key, value) ->
            storage[key] = value ?: ""
        }
    }
    
    private fun saveStorage() {
        sharedPreferences.edit().clear().apply()
        storage.forEach { (key, value) ->
            when (value) {
                is String -> sharedPreferences.edit().putString(key, value).apply()
                is Int -> sharedPreferences.edit().putInt(key, value).apply()
                is Long -> sharedPreferences.edit().putLong(key, value).apply()
                is Float -> sharedPreferences.edit().putFloat(key, value).apply()
                is Boolean -> sharedPreferences.edit().putBoolean(key, value).apply()
                else -> sharedPreferences.edit().putString(key, value.toString()).apply()
            }
        }
    }
    
    // MARK: - SDK Initialization
    
    @ReactMethod
    fun initSDK(config: ReadableMap, promise: Promise) {
        try {
            this.config = config.toWritableMap()
            
            val appId = config.getString("appId") ?: ""
            val appSecret = config.getString("appSecret") ?: ""
            val serverUrl = config.getString("serverUrl") ?: ""
            val debug = if (config.hasKey("debug")) config.getBoolean("debug") else false
            
            if (appId.isEmpty() || appSecret.isEmpty() || serverUrl.isEmpty()) {
                promise.reject("INVALID_CONFIG", "appId, appSecret, and serverUrl are required")
                return
            }
            
            loadStorage()
            
            val result = Arguments.createMap().apply {
                putBoolean("success", true)
                putString("appId", appId)
                putString("serverUrl", serverUrl)
            }
            
            promise.resolve(result)
        } catch (e: Exception) {
            promise.reject("INIT_ERROR", e.message, e)
        }
    }
    
    // MARK: - Applet Management
    
    @ReactMethod
    fun launchApplet(appletId: String, options: ReadableMap?, promise: Promise) {
        try {
            if (appletId.isEmpty()) {
                promise.reject("INVALID_APPLET_ID", "appletId is required")
                return
            }
            
            currentAppletId = appletId
            preloadCache.remove(appletId)
            
            val result = Arguments.createMap().apply {
                putString("id", appletId)
                putString("name", "Applet_$appletId")
                putString("version", "1.0.0")
                putString("status", "running")
                options?.let { putMap("launchOptions", it) }
            }
            
            promise.resolve(result)
        } catch (e: Exception) {
            promise.reject("LAUNCH_ERROR", e.message, e)
        }
    }
    
    @ReactMethod
    fun closeApplet(promise: Promise) {
        try {
            currentAppletId = null
            
            val result = Arguments.createMap().apply {
                putBoolean("success", true)
            }
            
            promise.resolve(result)
        } catch (e: Exception) {
            promise.reject("CLOSE_ERROR", e.message, e)
        }
    }
    
    @ReactMethod
    fun preloadApplet(appletId: String, promise: Promise) {
        try {
            if (appletId.isEmpty()) {
                promise.reject("INVALID_APPLET_ID", "appletId is required")
                return
            }
            
            preloadCache.add(appletId)
            
            val result = Arguments.createMap().apply {
                putBoolean("success", true)
                putBoolean("cached", true)
            }
            
            promise.resolve(result)
        } catch (e: Exception) {
            promise.reject("PRELOAD_ERROR", e.message, e)
        }
    }
    
    // MARK: - Cache Management
    
    @ReactMethod
    fun clearCache(promise: Promise) {
        try {
            preloadCache.clear()
            storage.clear()
            saveStorage()
            
            val result = Arguments.createMap().apply {
                putBoolean("success", true)
            }
            
            promise.resolve(result)
        } catch (e: Exception) {
            promise.reject("CLEAR_CACHE_ERROR", e.message, e)
        }
    }
    
    // MARK: - Storage
    
    @ReactMethod
    fun getStorage(key: String, promise: Promise) {
        try {
            val value = storage[key]
            when (value) {
                is String -> promise.resolve(value)
                is Int -> promise.resolve(value)
                is Double -> promise.resolve(value)
                is Boolean -> promise.resolve(value)
                null -> promise.resolve(null)
                else -> promise.resolve(value.toString())
            }
        } catch (e: Exception) {
            promise.reject("GET_STORAGE_ERROR", e.message, e)
        }
    }
    
    @ReactMethod
    fun setStorage(value: Any, key: String, promise: Promise) {
        try {
            storage[key] = value
            saveStorage()
            
            val result = Arguments.createMap().apply {
                putBoolean("success", true)
            }
            
            promise.resolve(result)
        } catch (e: Exception) {
            promise.reject("SET_STORAGE_ERROR", e.message, e)
        }
    }
    
    @ReactMethod
    fun removeStorage(key: String, promise: Promise) {
        try {
            storage.remove(key)
            saveStorage()
            
            val result = Arguments.createMap().apply {
                putBoolean("success", true)
            }
            
            promise.resolve(result)
        } catch (e: Exception) {
            promise.reject("REMOVE_STORAGE_ERROR", e.message, e)
        }
    }
    
    // MARK: - System Info
    
    @ReactMethod
    fun getSystemInfo(promise: Promise) {
        try {
            val windowManager = reactContext.getSystemService(Context.WINDOW_SERVICE) as WindowManager
            val displayMetrics = DisplayMetrics()
            
            @Suppress("DEPRECATION")
            windowManager.defaultDisplay.getMetrics(displayMetrics)
            
            val result = Arguments.createMap().apply {
                putString("brand", Build.BRAND)
                putString("model", Build.MODEL)
                putString("platform", "android")
                putString("system", Build.VERSION.RELEASE)
                putString("version", Build.VERSION.SDK_INT.toString())
                putString("language", java.util.Locale.getDefault().language)
                putDouble("pixelRatio", displayMetrics.density.toDouble())
                putDouble("screenWidth", displayMetrics.widthPixels.toDouble())
                putDouble("screenHeight", displayMetrics.heightPixels.toDouble())
                putDouble("windowWidth", displayMetrics.widthPixels.toDouble())
                putDouble("windowHeight", displayMetrics.heightPixels.toDouble())
                putDouble("statusBarHeight", getStatusBarHeight().toDouble())
                putDouble("navigationBarHeight", getNavigationBarHeight().toDouble())
            }
            
            promise.resolve(result)
        } catch (e: Exception) {
            promise.reject("GET_SYSTEM_INFO_ERROR", e.message, e)
        }
    }
    
    @ReactMethod
    fun getDeviceInfo(promise: Promise) {
        try {
            val result = Arguments.createMap().apply {
                putString("brand", Build.BRAND)
                putString("model", Build.MODEL)
                putString("deviceType", "phone")
                putString("system", "Android")
            }
            
            promise.resolve(result)
        } catch (e: Exception) {
            promise.reject("GET_DEVICE_INFO_ERROR", e.message, e)
        }
    }
    
    private fun getStatusBarHeight(): Int {
        var result = 0
        val resourceId = reactContext.resources.getIdentifier("status_bar_height", "dimen", "android")
        if (resourceId > 0) {
            result = reactContext.resources.getDimensionPixelSize(resourceId)
        }
        return result
    }
    
    private fun getNavigationBarHeight(): Int {
        var result = 0
        val resourceId = reactContext.resources.getIdentifier("navigation_bar_height", "dimen", "android")
        if (resourceId > 0) {
            result = reactContext.resources.getDimensionPixelSize(resourceId)
        }
        return result
    }
    
    // MARK: - UI Actions
    
    @ReactMethod
    fun showLoading(title: String, mask: Boolean, promise: Promise) {
        try {
            val result = Arguments.createMap().apply {
                putBoolean("success", true)
            }
            promise.resolve(result)
        } catch (e: Exception) {
            promise.reject("SHOW_LOADING_ERROR", e.message, e)
        }
    }
    
    @ReactMethod
    fun hideLoading(promise: Promise) {
        try {
            val result = Arguments.createMap().apply {
                putBoolean("success", true)
            }
            promise.resolve(result)
        } catch (e: Exception) {
            promise.reject("HIDE_LOADING_ERROR", e.message, e)
        }
    }
    
    @ReactMethod
    fun showToast(title: String, icon: String, duration: Double, promise: Promise) {
        try {
            val result = Arguments.createMap().apply {
                putBoolean("success", true)
            }
            promise.resolve(result)
        } catch (e: Exception) {
            promise.reject("SHOW_TOAST_ERROR", e.message, e)
        }
    }
    
    // MARK: - Navigation
    
    @ReactMethod
    fun navigateTo(url: String, promise: Promise) {
        try {
            val result = Arguments.createMap().apply {
                putBoolean("success", true)
            }
            promise.resolve(result)
        } catch (e: Exception) {
            promise.reject("NAVIGATE_TO_ERROR", e.message, e)
        }
    }
    
    @ReactMethod
    fun redirectTo(url: String, promise: Promise) {
        try {
            val result = Arguments.createMap().apply {
                putBoolean("success", true)
            }
            promise.resolve(result)
        } catch (e: Exception) {
            promise.reject("REDIRECT_TO_ERROR", e.message, e)
        }
    }
    
    @ReactMethod
    fun navigateBack(delta: Double, promise: Promise) {
        try {
            val result = Arguments.createMap().apply {
                putBoolean("success", true)
            }
            promise.resolve(result)
        } catch (e: Exception) {
            promise.reject("NAVIGATE_BACK_ERROR", e.message, e)
        }
    }
    
    @ReactMethod
    fun switchTab(url: String, promise: Promise) {
        try {
            val result = Arguments.createMap().apply {
                putBoolean("success", true)
            }
            promise.resolve(result)
        } catch (e: Exception) {
            promise.reject("SWITCH_TAB_ERROR", e.message, e)
        }
    }
    
    @ReactMethod
    fun getCurrentPage(promise: Promise) {
        try {
            promise.resolve("/pages/index/index")
        } catch (e: Exception) {
            promise.reject("GET_CURRENT_PAGE_ERROR", e.message, e)
        }
    }
}
