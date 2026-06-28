package com.microapp.sdk.platform

/**
 * Expect class for platform-specific Platform implementation
 */
expect class Platform() {
    val name: String
    val version: String
}

/**
 * Get the current platform type
 */
enum class PlatformType {
    ANDROID,
    IOS,
    JVM,
    JS,
    UNKNOWN;
    
    companion object {
        fun fromString(name: String): PlatformType {
            return when (name.lowercase()) {
                "android" -> ANDROID
                "ios" -> IOS
                "jvm" -> JVM
                "javascript", "js" -> JS
                else -> UNKNOWN
            }
        }
    }
}

/**
 * Get the current PlatformType
 */
fun Platform.getType(): PlatformType = PlatformType.fromString(name)
