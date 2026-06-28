package com.microapp.sdk.logger

import android.util.Log
import com.microapp.sdk.LogLevel

/**
 * Android Logcat implementation of Logger
 */
actual class Logger actual constructor(private val tag: String) {
    
    actual fun debug(message: String) {
        if (shouldLog(LogLevel.DEBUG)) {
            Log.d(tag, message)
        }
    }
    
    actual fun info(message: String) {
        if (shouldLog(LogLevel.INFO)) {
            Log.i(tag, message)
        }
    }
    
    actual fun warn(message: String) {
        if (shouldLog(LogLevel.WARN)) {
            Log.w(tag, message)
        }
    }
    
    actual fun error(message: String, throwable: Throwable?) {
        if (shouldLog(LogLevel.ERROR)) {
            if (throwable != null) {
                Log.e(tag, message, throwable)
            } else {
                Log.e(tag, message)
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
 * Android-specific logger utilities
 */
object AndroidLogger {
    fun init() {
        // Any Android-specific initialization
    }
}
