package com.microapp.sdk

/**
 * Extension functions for MicroAppConfig
 */
fun MicroAppConfig.isDebug(): Boolean = debug

fun MicroAppConfig.getTimeoutMillis(): Long = timeout

fun MicroAppConfig.getMaxConcurrentApplets(): Int = maxConcurrentApplets

fun MicroAppConfig.validate(): Boolean {
    return appId.isNotBlank() &&
           appSecret.isNotBlank() &&
           serverUrl.isNotBlank() &&
           timeout > 0 &&
           maxConcurrentApplets > 0
}

fun MicroAppConfig.toMap(): Map<String, Any?> {
    return mapOf(
        "appId" to appId,
        "appSecret" to appSecret,
        "serverUrl" to serverUrl,
        "debug" to debug,
        "logLevel" to logLevel.name,
        "timeout" to timeout,
        "maxConcurrentApplets" to maxConcurrentApplets
    )
}
