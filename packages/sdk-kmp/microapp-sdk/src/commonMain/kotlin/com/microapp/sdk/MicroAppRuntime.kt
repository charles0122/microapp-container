package com.microapp.sdk

import com.microapp.sdk.logger.Logger

/**
 * Runtime for managing applets lifecycle
 */
class MicroAppRuntime {
    
    private val logger = Logger(TAG)
    private var currentApplet: MicroAppInfo? = null
    private val preloadedApplets = mutableMapOf<String, MicroAppInfo>()
    
    fun initialize(config: MicroAppConfig) {
        logger.info("Runtime initializing with config: ${config.appId}")
        // Initialize platform-specific components
        initializePlatform()
    }
    
    private fun initializePlatform() {
        logger.info("Initializing platform: ${com.microapp.sdk.platform.Platform().name}")
    }
    
    suspend fun launchApplet(appletId: String, options: LaunchOptions?): MicroAppInfo {
        logger.info("Launching applet: $appletId")
        
        // Check if already running
        currentApplet?.let {
            if (it.id == appletId) {
                logger.info("Applet already running: $appletId")
                return it
            }
        }
        
        // Load applet info (mock implementation)
        val appletInfo = loadAppletInfo(appletId)
        
        // Preload if needed
        if (options?.initialPage != null) {
            logger.info("Loading initial page: ${options.initialPage}")
        }
        
        currentApplet = appletInfo
        return appletInfo
    }
    
    suspend fun closeApplet() {
        logger.info("Closing applet: ${currentApplet?.id}")
        currentApplet = null
    }
    
    suspend fun preloadApplet(appletId: String) {
        logger.info("Preloading applet: $appletId")
        val appletInfo = loadAppletInfo(appletId)
        preloadedApplets[appletId] = appletInfo
    }
    
    suspend fun clearCache() {
        logger.info("Clearing cache")
        currentApplet = null
        preloadedApplets.clear()
    }
    
    fun getCurrentApplet(): MicroAppInfo? = currentApplet
    
    fun getPreloadedApplet(appletId: String): MicroAppInfo? = preloadedApplets[appletId]
    
    private suspend fun loadAppletInfo(appletId: String): MicroAppInfo {
        // Mock implementation - in real SDK, this would fetch from server
        return MicroAppInfo(
            id = appletId,
            name = getAppletName(appletId),
            version = "1.0.0",
            description = "Sample micro-app: $appletId",
            icon = "https://example.com/icon.png",
            category = "utilities",
            window = WindowConfig(
                navigationBarTitle = getAppletName(appletId),
                navigationBarBackgroundColor = "#ffffff",
                backgroundColor = "#f5f5f5"
            )
        )
    }
    
    private fun getAppletName(appletId: String): String {
        return when (appletId) {
            "todo_app" -> "待办事项"
            "store_app" -> "小程序商店"
            "weather_app" -> "天气"
            else -> "小程序 ($appletId)"
        }
    }
    
    companion object {
        private const val TAG = "MicroAppRuntime"
    }
}
