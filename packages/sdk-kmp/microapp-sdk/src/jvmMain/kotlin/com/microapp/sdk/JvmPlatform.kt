package com.microapp.sdk

import com.microapp.sdk.platform.Platform as CommonPlatform

/**
 * JVM Platform implementation
 */
actual class Platform {
    actual val name: String = "JVM"
    actual val version: String = System.getProperty("java.version") ?: "unknown"
    
    actual companion object {
        actual fun getInstance(): Platform = Platform()
    }
}

fun Platform.getJavaVendor(): String {
    return System.getProperty("java.vendor") ?: "unknown"
}

fun Platform.getJavaVendorVersion(): String {
    return System.getProperty("java.vendor.version") ?: "unknown"
}

fun Platform.getOsName(): String {
    return System.getProperty("os.name") ?: "unknown"
}

fun Platform.getOsArch(): String {
    return System.getProperty("os.arch") ?: "unknown"
}

fun Platform.getOsVersion(): String {
    return System.getProperty("os.version") ?: "unknown"
}
