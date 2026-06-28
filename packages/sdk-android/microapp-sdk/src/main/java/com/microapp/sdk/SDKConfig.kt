package com.microapp.sdk

data class SDKConfig(
    val appId: String,
    val appSecret: String,
    val serverUrl: String,
    val debug: Boolean = false
) {
    val apiBaseUrl: String
        get() = "$serverUrl/api"

    val uploadUrl: String
        get() = "$serverUrl/upload"

    val downloadUrl: String
        get() = "$serverUrl/download"

    companion object {
        const val DEFAULT_SERVER_URL = "https://api.microapp.com"
        const val DEFAULT_DEBUG = false
    }
}