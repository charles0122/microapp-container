package com.microapp.sdk.bridge

import com.microapp.sdk.api.AppBaseInfo
import com.microapp.sdk.api.NetworkType
import com.microapp.sdk.api.SystemAPI
import com.microapp.sdk.api.SystemInfo
import com.microapp.sdk.logger.Logger

/**
 * System Bridge - Provides access to system operations
 */
class SystemBridge(private val appletId: String) : SystemAPI {
    
    private val logger = Logger("SystemBridge[$appletId]")
    
    override suspend fun getSystemInfo(): SystemInfo {
        logger.debug("getSystemInfo")
        return getSystemInfoImpl()
    }
    
    override suspend fun getNetworkType(): NetworkType {
        logger.debug("getNetworkType")
        return getNetworkTypeImpl()
    }
    
    override suspend fun getAppBaseInfo(): AppBaseInfo {
        logger.debug("getAppBaseInfo")
        return getAppBaseInfoImpl()
    }
    
    /**
     * Make a network request
     */
    suspend fun request(options: NetworkRequestOptions): NetworkResponse {
        logger.debug("request: ${options.url}")
        return requestImpl(options)
    }
    
    /**
     * Set clipboard content
     */
    suspend fun setClipboardData(data: String) {
        logger.debug("setClipboardData")
        setClipboardDataImpl(data)
    }
    
    /**
     * Get clipboard content
     */
    suspend fun getClipboardData(): String? {
        logger.debug("getClipboardData")
        return getClipboardDataImpl()
    }
    
    /**
     * Set screen brightness
     */
    suspend fun setScreenBrightness(value: Double) {
        logger.debug("setScreenBrightness: $value")
        setScreenBrightnessImpl(value)
    }
    
    /**
     * Keep screen on
     */
    suspend fun setKeepScreenOn(keepOn: Boolean) {
        logger.debug("setKeepScreenOn: $keepOn")
        setKeepScreenOnImpl(keepOn)
    }
    
    /**
     * Vibrate device
     */
    suspend fun vibrate() {
        logger.debug("vibrate")
        vibrateImpl()
    }
    
    // Platform-specific implementations
    protected open fun getSystemInfoImpl(): SystemInfo {
        return SystemInfo(
            brand = "Unknown",
            model = "Unknown",
            system = "Unknown",
            version = "1.0.0",
            platform = "Unknown",
            screenWidth = 375,
            screenHeight = 812,
            statusBarHeight = 44,
            language = "zh-CN",
            pixelRatio = 2.0
        )
    }
    
    protected open fun getNetworkTypeImpl(): NetworkType {
        return NetworkType.UNKNOWN
    }
    
    protected open fun getAppBaseInfoImpl(): AppBaseInfo {
        val config = MicroAppSDK.getConfig()
        return AppBaseInfo(
            appId = config?.appId ?: "unknown",
            appName = "MicroApp",
            appVersion = "1.0.0",
            appLanguage = "zh-CN"
        )
    }
    
    protected open suspend fun requestImpl(options: NetworkRequestOptions): NetworkResponse {
        return NetworkResponse(
            statusCode = 200,
            data = "{}",
            headers = emptyMap()
        )
    }
    
    protected open fun setClipboardDataImpl(data: String) {
        // Override in platform-specific implementations
    }
    
    protected open fun getClipboardDataImpl(): String? {
        // Override in platform-specific implementations
        return null
    }
    
    protected open fun setScreenBrightnessImpl(value: Double) {
        // Override in platform-specific implementations
    }
    
    protected open fun setKeepScreenOnImpl(keepOn: Boolean) {
        // Override in platform-specific implementations
    }
    
    protected open fun vibrateImpl() {
        // Override in platform-specific implementations
    }
}

/**
 * Network request options
 */
data class NetworkRequestOptions(
    val url: String,
    val method: String = "GET",
    val headers: Map<String, String>? = null,
    val data: Any? = null,
    val timeout: Long? = null
)

/**
 * Network response
 */
data class NetworkResponse(
    val statusCode: Int,
    val data: String,
    val headers: Map<String, String>
)
