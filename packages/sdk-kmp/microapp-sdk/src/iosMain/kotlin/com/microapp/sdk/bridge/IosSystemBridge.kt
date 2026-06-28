package com.microapp.sdk.bridge

import com.microapp.sdk.api.AppBaseInfo
import com.microapp.sdk.api.NetworkType
import com.microapp.sdk.api.SystemInfo

/**
 * iOS-specific SystemBridge implementation
 */
class IosSystemBridge(appletId: String) : SystemBridge(appletId) {
    
    override fun getSystemInfoImpl(): SystemInfo {
        // Swift interop would provide UIDevice.current
        return SystemInfo(
            brand = "Apple",
            model = getDeviceModel(),
            system = "iOS ${getIOSVersion()}",
            version = getIOSVersion(),
            platform = "iOS",
            screenWidth = getScreenWidth(),
            screenHeight = getScreenHeight(),
            statusBarHeight = getStatusBarHeight(),
            language = getLanguage(),
            pixelRatio = getScale()
        )
    }
    
    override fun getNetworkTypeImpl(): NetworkType {
        // Would use NWPathMonitor
        return NetworkType.UNKNOWN
    }
    
    override fun getAppBaseInfoImpl(): AppBaseInfo {
        val config = com.microapp.sdk.MicroAppSDK.getConfig()
        return AppBaseInfo(
            appId = config?.appId ?: "unknown",
            appName = "MicroApp",
            appVersion = "1.0.0",
            appLanguage = getLanguage()
        )
    }
    
    override fun setClipboardDataImpl(data: String) {
        // Would use UIPasteboard.general
    }
    
    override fun getClipboardDataImpl(): String? {
        // Would use UIPasteboard.general.string
        return null
    }
    
    override fun setScreenBrightnessImpl(value: Double) {
        // Would use UIScreen.main.brightness
    }
    
    override fun setKeepScreenOnImpl(keepOn: Boolean) {
        // Would use UIApplication.shared.isIdleTimerDisabled
    }
    
    override fun vibrateImpl() {
        // Would use UIImpactFeedbackGenerator
    }
    
    private fun getDeviceModel(): String = "iOS Device"
    private fun getIOSVersion(): String = "15.0"
    private fun getScreenWidth(): Int = 375
    private fun getScreenHeight(): Int = 812
    private fun getStatusBarHeight(): Int = 44
    private fun getLanguage(): String = "zh-Hans"
    private fun getScale(): Double = 2.0
}
