package com.microapp.sdk

import com.microapp.sdk.platform.Platform as CommonPlatform

/**
 * JavaScript Platform implementation
 */
@OptIn(ExperimentalJsExportApi::class)
@JsExport
actual class Platform {
    actual val name: String = "JavaScript"
    actual val version: String = "1.0"
    
    actual companion object {
        actual fun getInstance(): Platform = Platform()
    }
}

@OptIn(ExperimentalJsExportApi::class)
@JsExport
fun Platform.getBrowserName(): String {
    return "Unknown"
}

@OptIn(ExperimentalJsExportApi::class)
@JsExport
fun Platform.getBrowserVersion(): String {
    return "1.0"
}
