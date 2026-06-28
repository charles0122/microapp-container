package com.microapp.sdk.logger

import com.microapp.sdk.LogLevel
import org.w3c.console.Console

/**
 * JavaScript console implementation of Logger
 */
@OptIn(ExperimentalJsExportApi::class)
@JsExport
actual class Logger actual constructor(private val tag: String) {
    
    actual fun debug(message: String) {
        if (shouldLog(LogLevel.DEBUG)) {
            console.log("DEBUG: [$tag] $message")
        }
    }
    
    actual fun info(message: String) {
        if (shouldLog(LogLevel.INFO)) {
            console.log("INFO: [$tag] $message")
        }
    }
    
    actual fun warn(message: String) {
        if (shouldLog(LogLevel.WARN)) {
            console.warn("WARN: [$tag] $message")
        }
    }
    
    actual fun error(message: String, throwable: Throwable?) {
        if (shouldLog(LogLevel.ERROR)) {
            console.error("ERROR: [$tag] $message")
            if (throwable != null) {
                console.error(throwable.message)
            }
        }
    }
    
    private fun shouldLog(level: LogLevel): Boolean {
        return level.ordinal >= getMinimumLevel().ordinal
    }
    
    private fun getMinimumLevel(): LogLevel {
        return com.microapp.sdk.MicroAppSDK.getConfig()?.logLevel ?: LogLevel.INFO
    }
}

/**
 * JS-specific logger utilities
 */
@OptIn(ExperimentalJsExportApi::class)
@JsExport
object JsLogger {
    fun init() {
        // JS-specific initialization
    }
}
