package com.microapp.sdk.bridge

import com.microapp.sdk.MicroAppSDK
import com.microapp.sdk.api.AppBaseInfo
import com.microapp.sdk.api.NetworkType
import com.microapp.sdk.api.SystemInfo

/**
 * JVM-specific SystemBridge implementation
 */
class JvmSystemBridge(appletId: String) : SystemBridge(appletId) {
    
    override fun getSystemInfoImpl(): SystemInfo {
        return SystemInfo(
            brand = "JVM",
            model = System.getProperty("os.name") ?: "unknown",
            system = System.getProperty("os.name") ?: "unknown",
            version = System.getProperty("os.version") ?: "unknown",
            platform = "JVM",
            screenWidth = 1920,
            screenHeight = 1080,
            statusBarHeight = 0,
            language = System.getProperty("user.language") ?: "en",
            pixelRatio = 1.0
        )
    }
    
    override fun getNetworkTypeImpl(): NetworkType {
        return NetworkType.UNKNOWN
    }
    
    override fun getAppBaseInfoImpl(): AppBaseInfo {
        val config = MicroAppSDK.getConfig()
        return AppBaseInfo(
            appId = config?.appId ?: "unknown",
            appName = "MicroApp",
            appVersion = "1.0.0",
            appLanguage = System.getProperty("user.language") ?: "en"
        )
    }
    
    override fun setClipboardDataImpl(data: String) {
        // JVM doesn't have a standard clipboard API
        // Would need to use AWT Robot or a library
    }
    
    override fun getClipboardDataImpl(): String? {
        // JVM doesn't have a standard clipboard API
        return null
    }
    
    override fun setScreenBrightnessImpl(value: Double) {
        // Not applicable for JVM
    }
    
    override fun setKeepScreenOnImpl(keepOn: Boolean) {
        // Not applicable for JVM
    }
    
    override fun vibrateImpl() {
        // Not applicable for JVM
    }
}
