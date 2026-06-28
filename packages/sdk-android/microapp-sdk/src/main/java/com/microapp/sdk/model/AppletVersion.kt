package com.microapp.sdk.model

data class AppletVersion(
    val version: String,
    val releaseDate: Long,
    val releaseNotes: String,
    val minSdkVersion: Int,
    val downloadUrl: String,
    val size: Long,
    val isLatest: Boolean = false
) {
    companion object {
        const val VERSION_PATTERN = """^\d+\.\d+\.\d+$"""

        fun isValidVersion(version: String): Boolean {
            return version.matches(Regex(VERSION_PATTERN))
        }
    }
}