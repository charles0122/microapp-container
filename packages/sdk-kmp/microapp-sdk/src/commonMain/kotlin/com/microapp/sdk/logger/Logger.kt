package com.microapp.sdk.logger

/**
 * Expect class for platform-specific Logger implementation
 */
expect class Logger(tag: String) {
    fun debug(message: String)
    fun info(message: String)
    fun warn(message: String)
    fun error(message: String, throwable: Throwable? = null)
}

/**
 * Log level filter
 */
object LogLevelFilter {
    var minimumLevel: com.microapp.sdk.LogLevel = com.microapp.sdk.LogLevel.INFO
    
    fun shouldLog(level: com.microapp.sdk.LogLevel): Boolean {
        return level.ordinal >= minimumLevel.ordinal
    }
}
