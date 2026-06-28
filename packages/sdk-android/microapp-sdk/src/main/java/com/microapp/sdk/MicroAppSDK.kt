package com.microapp.sdk

import com.microapp.sdk.manager.AppletManager
import com.microapp.sdk.manager.PackageManager
import com.microapp.sdk.manager.StorageManager
import com.microapp.sdk.model.AppletInfo
import com.microapp.sdk.util.Logger
import kotlinx.coroutines.sync.Mutex
import kotlinx.coroutines.sync.withLock

object MicroAppSDK {

    private val mutex = Mutex()
    private var _isInitialized = false
    private var _currentApplet: AppletInfo? = null
    private var config: SDKConfig? = null

    val isInitialized: Boolean
        get() = _isInitialized

    val currentApplet: AppletInfo?
        get() = _currentApplet

    suspend fun init(
        appId: String,
        appSecret: String,
        serverUrl: String,
        debug: Boolean = false
    ) = mutex.withLock {
        if (_isInitialized) {
            Logger.w("MicroAppSDK", "SDK already initialized")
            return@withLock
        }

        config = SDKConfig(
            appId = appId,
            appSecret = appSecret,
            serverUrl = serverUrl,
            debug = debug
        )

        Logger.init(debug)
        Logger.i("MicroAppSDK", "Initializing MicroAppSDK...")

        StorageManager.init()
        PackageManager.init()
        AppletManager.init()

        _isInitialized = true
        Logger.i("MicroAppSDK", "MicroAppSDK initialized successfully")
    }

    suspend fun launchApplet(
        appletId: String,
        version: String? = null,
        query: Map<String, String>? = null,
        scene: Int? = null
    ) {
        checkInitialized()
        Logger.i("MicroAppSDK", "Launching applet: $appletId, version: $version")

        val appletInfo = AppletManager.loadApplet(appletId, version)
        _currentApplet = appletInfo

        Logger.i("MicroAppSDK", "Applet launched: ${appletInfo.name}")
    }

    suspend fun closeApplet() {
        checkInitialized()
        Logger.i("MicroAppSDK", "Closing applet: ${_currentApplet?.name}")

        _currentApplet?.let { applet ->
            AppletManager.unloadApplet(applet.id)
        }
        _currentApplet = null
    }

    suspend fun preloadApplet(appletId: String, version: String? = null) {
        checkInitialized()
        Logger.i("MicroAppSDK", "Preloading applet: $appletId")

        AppletManager.preloadApplet(appletId, version)
    }

    suspend fun clearCache() {
        checkInitialized()
        Logger.i("MicroAppSDK", "Clearing cache")

        PackageManager.clearCache()
        StorageManager.clearAll()
    }

    fun getConfig(): SDKConfig? = config

    private fun checkInitialized() {
        if (!_isInitialized) {
            throw IllegalStateException("MicroAppSDK not initialized. Call init() first.")
        }
    }
}