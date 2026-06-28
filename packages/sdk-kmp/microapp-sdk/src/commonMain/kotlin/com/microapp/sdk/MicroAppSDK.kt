package com.microapp.sdk

import com.microapp.sdk.api.*
import com.microapp.sdk.logger.Logger
import com.microapp.sdk.platform.Platform
import com.microapp.sdk.storage.StorageManager
import kotlinx.coroutines.sync.Mutex
import kotlinx.coroutines.sync.withLock

/**
 * Kotlin Multiplatform MicroApp SDK
 * 
 * This SDK provides a container for running mini-programs (applets) across
 * Android, iOS, JVM, and Web platforms using Kotlin Multiplatform technology.
 */
class MicroAppSDK private constructor() {
    
    private val runtime = MicroAppRuntime()
    private val logger = Logger(TAG)
    private val mutex = Mutex()
    
    companion object {
        private const val TAG = "MicroAppSDK"
        
        @Volatile
        private var instance: MicroAppSDK? = null
        
        private var isInitialized = false
        private var currentConfig: MicroAppConfig? = null
        
        fun getInstance(): MicroAppSDK {
            return instance ?: synchronized(this) {
                instance ?: MicroAppSDK().also { instance = it }
            }
        }
        
        /**
         * Initialize the SDK with configuration
         */
        suspend fun init(config: MicroAppConfig) {
            mutex.withLock {
                if (isInitialized) {
                    Logger(TAG).warn("SDK already initialized")
                    return
                }
                
                currentConfig = config
                isInitialized = true
                
                val logger = Logger(TAG)
                logger.info("Initializing MicroApp SDK...")
                logger.info("Platform: ${Platform().name} ${Platform().version}")
                logger.info("AppId: ${config.appId}")
                logger.info("ServerUrl: ${config.serverUrl}")
                logger.info("Debug: ${config.debug}")
                
                // Initialize runtime
                getInstance().runtime.initialize(config)
                
                logger.info("MicroApp SDK initialized successfully")
            }
        }
        
        /**
         * Launch an applet with the given ID
         */
        suspend fun launchApplet(appletId: String, options: LaunchOptions? = null): MicroAppInfo {
            checkInitialized()
            
            val logger = Logger(TAG)
            logger.info("Launching applet: $appletId")
            
            val info = getInstance().runtime.launchApplet(appletId, options)
            logger.info("Applet launched: ${info.name} v${info.version}")
            
            return info
        }
        
        /**
         * Close the current applet
         */
        suspend fun closeApplet() {
            checkInitialized()
            getInstance().runtime.closeApplet()
        }
        
        /**
         * Preload an applet for faster subsequent launch
         */
        suspend fun preloadApplet(appletId: String) {
            checkInitialized()
            getInstance().runtime.preloadApplet(appletId)
        }
        
        /**
         * Clear all cached applets and data
         */
        suspend fun clearCache() {
            checkInitialized()
            getInstance().runtime.clearCache()
        }
        
        /**
         * Get information about the currently running applet
         */
        fun getCurrentApplet(): MicroAppInfo? {
            return getInstance().runtime.getCurrentApplet()
        }
        
        /**
         * Check if the SDK has been initialized
         */
        fun isInitialized(): Boolean = isInitialized
        
        /**
         * Get the current SDK configuration
         */
        fun getConfig(): MicroAppConfig? = currentConfig
        
        private fun checkInitialized() {
            if (!isInitialized) {
                throw IllegalStateException("MicroAppSDK has not been initialized. Call MicroAppSDK.init() first.")
            }
        }
    }
}

/**
 * SDK Configuration
 */
data class MicroAppConfig(
    val appId: String,
    val appSecret: String,
    val serverUrl: String,
    val debug: Boolean = false,
    val logLevel: LogLevel = LogLevel.INFO,
    val timeout: Long = 30000,
    val maxConcurrentApplets: Int = 3
)

/**
 * Options for launching an applet
 */
data class LaunchOptions(
    val version: String? = null,
    val query: Map<String, String>? = null,
    val scene: Int? = null,
    val initialPage: String? = null
)

/**
 * Information about a micro-app (applet)
 */
data class MicroAppInfo(
    val id: String,
    val name: String,
    val version: String,
    val description: String? = null,
    val icon: String? = null,
    val category: String? = null,
    val window: WindowConfig? = null,
    val tabBar: TabBarConfig? = null
)

/**
 * Window configuration for an applet
 */
data class WindowConfig(
    val navigationBarTitle: String? = null,
    val navigationBarBackgroundColor: String? = null,
    val navigationBarTextStyle: String? = null,
    val backgroundColor: String? = null,
    val backgroundTextStyle: String? = null,
    val enablePullDownRefresh: Boolean = false
)

/**
 * Tab bar configuration for an applet
 */
data class TabBarConfig(
    val list: List<TabBarItem>? = null,
    val color: String? = null,
    val selectedColor: String? = null,
    val backgroundColor: String? = null,
    val borderStyle: String? = null
)

/**
 * A tab bar item
 */
data class TabBarItem(
    val pagePath: String,
    val text: String,
    val iconPath: String? = null,
    val selectedIconPath: String? = null
)

/**
 * Log levels
 */
enum class LogLevel {
    DEBUG, INFO, WARN, ERROR
}
