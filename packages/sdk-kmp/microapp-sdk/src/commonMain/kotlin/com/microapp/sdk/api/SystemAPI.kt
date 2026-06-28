package com.microapp.sdk.api

/**
 * System API interface
 */
interface SystemAPI {
    /**
     * Get system information
     */
    suspend fun getSystemInfo(): SystemInfo
    
    /**
     * Get network type
     */
    suspend fun getNetworkType(): NetworkType
    
    /**
     * Get app base information
     */
    suspend fun getAppBaseInfo(): AppBaseInfo
}

/**
 * System information
 */
data class SystemInfo(
    val brand: String,
    val model: String,
    val system: String,
    val version: String,
    val platform: String,
    val screenWidth: Int,
    val screenHeight: Int,
    val statusBarHeight: Int,
    val language: String,
    val pixelRatio: Double
) {
    fun getVersionCode(): Int {
        return version.split(".").firstOrNull()?.toIntOrNull() ?: 1
    }
    
    fun isIOS(): Boolean = platform.lowercase() == "ios"
    
    fun isAndroid(): Boolean = platform.lowercase() == "android"
}

/**
 * Network type enum
 */
enum class NetworkType {
    WIFI,
    MOBILE,
    NONE,
    UNKNOWN;
    
    fun isConnected(): Boolean = this != NONE
    
    fun isWifi(): Boolean = this == WIFI
    
    fun isMobile(): Boolean = this == MOBILE
}

/**
 * App base information
 */
data class AppBaseInfo(
    val appId: String,
    val appName: String,
    val appVersion: String,
    val appLanguage: String
) {
    fun getVersionCode(): Int {
        return appVersion.split(".").firstOrNull()?.toIntOrNull() ?: 1
    }
}
