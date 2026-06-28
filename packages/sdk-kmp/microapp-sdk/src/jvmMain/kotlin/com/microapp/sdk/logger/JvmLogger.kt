package com.microapp.sdk.logger

import com.microapp.sdk.LogLevel
import java.time.LocalDateTime
import java.time.format.DateTimeFormatter

/**
 * JVM Console implementation of Logger
 */
actual class Logger actual constructor(private val tag: String) {
    
    private val dateFormatter = DateTimeFormatter.ofPattern("yyyy-MM-dd HH:mm:ss.SSS")
    
    actual fun debug(message: String) {
        if (shouldLog(LogLevel.DEBUG)) {
            println("${formatTime()} DEBUG: [$tag] $message")
        }
    }
    
    actual fun info(message: String) {
        if (shouldLog(LogLevel.INFO)) {
            println("${formatTime()} INFO: [$tag] $message")
        }
    }
    
    actual fun warn(message: String) {
        if (shouldLog(LogLevel.WARN)) {
            println("${formatTime()} WARN: [$tag] $message")
        }
    }
    
    actual fun error(message: String, throwable: Throwable?) {
        if (shouldLog(LogLevel.ERROR)) {
            println("${formatTime()} ERROR: [$tag] $message")
            throwable?.printStackTrace()
        }
    }
    
    private fun formatTime(): String {
        return LocalDateTime.now().format(dateFormatter)
    }
    
    private fun shouldLog(level: LogLevel): Boolean {
        return level.ordinal >= getMinimumLevel().ordinal
    }
    
    private fun getMinimumLevel(): LogLevel {
        return com.microapp.sdk.MicroAppSDK.getConfig()?.logLevel ?: LogLevel.INFO
    }
}

/**
 * JVM-specific logger utilities
 */
object JvmLogger {
    fun init() {
        // JVM-specific initialization
    }
}
