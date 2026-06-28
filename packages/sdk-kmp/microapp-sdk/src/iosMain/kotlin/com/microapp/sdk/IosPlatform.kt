package com.microapp.sdk

import com.microapp.sdk.platform.Platform as CommonPlatform
import platform.Foundation.NSUserDefaults
import platform.UIKit.UIScreen

/**
 * iOS Platform implementation
 */
actual class Platform {
    actual val name: String = "iOS"
    actual val version: String = getIOSVersion()
    
    actual companion object {
        actual fun getInstance(): Platform = Platform()
    }
}

private fun getIOSVersion(): String {
    // Swift interop would provide UIDevice.current.systemVersion
    return "15.0"
}

fun Platform.getDeviceModel(): String {
    // Would use UIDevice.current.model
    return "iOS Device"
}

fun Platform.getDeviceName(): String {
    // Would use UIDevice.current.name
    return "iOS Device"
}
