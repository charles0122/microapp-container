package com.microapp.sdk.util

import android.util.Log
import java.text.SimpleDateFormat
import java.util.Date
import java.util.Locale

object Logger {
    private var isDebug = false
    private const val TAG_PREFIX = "MicroApp_"

    fun init(debug: Boolean) {
        isDebug = debug
        i("Logger", "Logger initialized with debug=$debug")
    }

    fun d(tag: String, message: String) {
        if (isDebug) {
            log(Log.DEBUG, tag, message)
        }
    }

    fun i(tag: String, message: String) {
        log(Log.INFO, tag, message)
    }

    fun w(tag: String, message: String) {
        log(Log.WARN, tag, message)
    }

    fun e(tag: String, message: String, throwable: Throwable? = null) {
        log(Log.ERROR, tag, message, throwable)
    }

    private fun log(level: Int, tag: String, message: String, throwable: Throwable? = null) {
        val fullTag = "$TAG_PREFIX$tag"
        val timestamp = getTimestamp()

        val logMessage = if (throwable != null) {
            "$message\n${Log.getStackTraceString(throwable)}"
        } else {
            message
        }

        when (level) {
            Log.DEBUG -> Log.d(fullTag, "[$timestamp] $logMessage")
            Log.INFO -> Log.i(fullTag, "[$timestamp] $logMessage")
            Log.WARN -> Log.w(fullTag, "[$timestamp] $logMessage")
            Log.ERROR -> Log.e(fullTag, "[$timestamp] $logMessage")
            else -> Log.v(fullTag, "[$timestamp] $logMessage")
        }
    }

    private fun getTimestamp(): String {
        val sdf = SimpleDateFormat("HH:mm:ss.SSS", Locale.getDefault())
        return sdf.format(Date())
    }

    fun formatMethodName(methodName: String, vararg args: Any?): String {
        val argsString = args.joinToString(", ") { it?.toString() ?: "null" }
        return "$methodName($argsString)"
    }
}