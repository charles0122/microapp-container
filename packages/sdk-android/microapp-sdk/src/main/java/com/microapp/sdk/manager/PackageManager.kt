package com.microapp.sdk.manager

import com.microapp.sdk.model.AppletVersion
import com.microapp.sdk.util.Logger
import kotlinx.coroutines.sync.Mutex
import kotlinx.coroutines.sync.withLock
import java.io.File

object PackageManager {
    private val mutex = Mutex()
    private val packageCache = mutableMapOf<String, PackageInfo>()
    private val cacheDir: File? = null

    data class PackageInfo(
        val packageId: String,
        val appletId: String,
        val version: String,
        val path: String,
        val size: Long,
        val downloadedAt: Long
    )

    fun init() {
        Logger.d("PackageManager", "Initializing PackageManager")
    }

    suspend fun getPackage(appletId: String, version: String? = null): PackageInfo? = mutex.withLock {
        val cacheKey = "$appletId:${version ?: "latest"}"

        packageCache[cacheKey]?.let { cached ->
            Logger.d("PackageManager", "Package found in cache: $cacheKey")
            return@withLock cached
        }

        val packageInfo = downloadPackage(appletId, version)
        packageInfo?.let {
            packageCache[cacheKey] = it
        }

        return@withLock packageInfo
    }

    private suspend fun downloadPackage(appletId: String, version: String?): PackageInfo? {
        Logger.i("PackageManager", "Downloading package: $appletId, version: $version")

        return PackageInfo(
            packageId = "${appletId}_${version ?: "1.0.0"}",
            appletId = appletId,
            version = version ?: "1.0.0",
            path = "/data/packages/$appletId",
            size = 1024 * 100,
            downloadedAt = System.currentTimeMillis()
        )
    }

    suspend fun preloadPackage(appletId: String, version: String? = null) = mutex.withLock {
        Logger.i("PackageManager", "Preloading package: $appletId")

        val packageInfo = downloadPackage(appletId, version)
        packageInfo?.let {
            packageCache["${appletId}_preload"] = it
        }
    }

    suspend fun removePackage(appletId: String, version: String? = null) = mutex.withLock {
        Logger.i("PackageManager", "Removing package: $appletId")

        val keysToRemove = packageCache.keys.filter {
            it.startsWith("$appletId:") || it.startsWith("${appletId}_")
        }
        keysToRemove.forEach { packageCache.remove(it) }
    }

    suspend fun clearCache() = mutex.withLock {
        Logger.i("PackageManager", "Clearing package cache")
        packageCache.clear()
    }

    suspend fun getCacheSize(): Long = mutex.withLock {
        return@withLock packageCache.values.sumOf { it.size }
    }

    suspend fun getCachedPackages(): List<PackageInfo> = mutex.withLock {
        return@withLock packageCache.values.toList()
    }

    suspend fun isPackageCached(appletId: String, version: String? = null): Boolean = mutex.withLock {
        val cacheKey = "$appletId:${version ?: "latest"}"
        return@withLock packageCache.containsKey(cacheKey)
    }

    data class AppletPackage(
        val packageId: String,
        val appletId: String,
        val version: String,
        val mainScript: String,
        val pages: List<String>,
        val assets: Map<String, ByteArray>
    )

    fun parsePackage(packageInfo: PackageInfo): AppletPackage? {
        Logger.d("PackageManager", "Parsing package: ${packageInfo.packageId}")

        return AppletPackage(
            packageId = packageInfo.packageId,
            appletId = packageInfo.appletId,
            version = packageInfo.version,
            mainScript = "console.log('parsed');",
            pages = listOf("pages/index/index"),
            assets = emptyMap()
        )
    }
}