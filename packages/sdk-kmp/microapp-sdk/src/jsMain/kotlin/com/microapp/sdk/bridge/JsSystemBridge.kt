package com.microapp.sdk.bridge

import com.microapp.sdk.MicroAppSDK
import com.microapp.sdk.api.AppBaseInfo
import com.microapp.sdk.api.NetworkType
import com.microapp.sdk.api.SystemInfo
import kotlinx.browser.window
import kotlinx.coroutines.await
import kotlinx.js.JsObject

/**
 * JavaScript-specific SystemBridge implementation
 */
class JsSystemBridge(appletId: String) : SystemBridge(appletId) {
    
    override fun getSystemInfoImpl(): SystemInfo {
        return SystemInfo(
            brand = "Web",
            model = "Browser",
            system = "Web Browser",
            version = "1.0",
            platform = "JavaScript",
            screenWidth = window.innerWidth,
            screenHeight = window.innerHeight,
            statusBarHeight = 0,
            language = window.navigator.language,
            pixelRatio = 1.0
        )
    }
    
    override fun getNetworkTypeImpl(): NetworkType {
        // Would need to use navigator.connection
        return NetworkType.UNKNOWN
    }
    
    override fun getAppBaseInfoImpl(): AppBaseInfo {
        val config = MicroAppSDK.getConfig()
        return AppBaseInfo(
            appId = config?.appId ?: "unknown",
            appName = "MicroApp",
            appVersion = "1.0.0",
            appLanguage = window.navigator.language
        )
    }
    
    override fun setClipboardDataImpl(data: String) {
        // Would use navigator.clipboard
        kotlinx.browser.document.let { doc ->
            val textarea = doc.createElement("textarea") as org.w3c.dom.HTMLTextAreaElement
            textarea.value = data
            doc.body?.appendChild(textarea)
            textarea.select()
            doc.execCommand("copy")
            doc.body?.removeChild(textarea)
        }
    }
    
    override fun getClipboardDataImpl(): String? {
        // Would use navigator.clipboard
        return null
    }
    
    override fun setScreenBrightnessImpl(value: Double) {
        // Not applicable for web
    }
    
    override fun setKeepScreenOnImpl(keepOn: Boolean) {
        // Not applicable for web
    }
    
    override fun vibrateImpl() {
        // Not applicable for web (though some browsers support)
    }
}
