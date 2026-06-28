package com.microapp.sdk.logger

import com.microapp.sdk.LogLevel
import platform.Foundation.NSLog

/**
 * iOS NSLog implementation of Logger
 */
actual class Logger actual constructor(private val tag: String) {
    
    actual fun debug(message: String) {
        if (shouldLog(LogLevel.DEBUG)) {
            NSLog("DEBUG: [$tag] $message")
        }
    }
    
    actual fun info(message: String) {
        if (shouldLog(LogLevel.INFO)) {
            NSLog("INFO: [$tag] $message")
        }
    }
    
    actual fun warn(message: String) {
        if (shouldLog(LogLevel.WARN)) {
            NSLog("WARN: [$tag] $message")
        }
    }
    
    actual fun error(message: String, throwable: Throwable?) {
        if (shouldLog(LogLevel.ERROR)) {
            if (throwable != null) {
                NSLog("ERROR: [$tag] $message - ${throwable.message}")
            } else {
                NSLog("ERROR: [$tag] $message")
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
 * iOS-specific logger utilities
 */
object IosLogger {
    fun init() {
        // iOS-specific initialization
    }
}
