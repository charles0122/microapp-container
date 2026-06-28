package com.microapp.sdk

import android.os.Build
import com.microapp.sdk.platform.Platform as CommonPlatform

/**
 * Android Platform implementation
 */
actual class Platform {
    actual val name: String = "Android"
    actual val version: String = Build.VERSION.SDK_INT.toString()
    
    actual companion object {
        actual fun getInstance(): Platform = Platform()
    }
}

fun Platform.getAndroidVersion(): String {
    return Build.VERSION.RELEASE
}

fun Platform.getDeviceModel(): String {
    return Build.MODEL
}

fun Platform.getDeviceBrand(): String {
    return Build.BRAND
}
