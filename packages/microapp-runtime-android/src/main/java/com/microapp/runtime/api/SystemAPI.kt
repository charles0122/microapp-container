package com.microapp.runtime.api

import android.app.ActivityManager
import android.content.Context
import android.content.pm.PackageManager
import android.os.Build
import android.os.Environment
import android.os.StatFs
import android.provider.Settings
import android.util.DisplayMetrics
import java.io.BufferedReader
import java.io.File
import java.io.FileReader
import java.io.IOException

/**
 * 系统 API
 */
class SystemAPI(private val context: Context) {

    /**
     * 获取系统信息
     */
    fun getSystemInfo(): Map<String, Any> {
        return mapOf(
            "brand" to Build.BRAND,
            "model" to Build.MODEL,
            "platform" to "android",
            "system" to Build.VERSION.RELEASE,
            "version" to getAppVersion(),
            "SDKVersion" to Build.VERSION.SDK_INT.toString()
        )
    }

    /**
     * 获取设备信息
     */
    fun getDeviceInfo(): Map<String, Any> {
        val displayMetrics = DisplayMetrics()
        if (context is Activity) {
            context.windowManager.defaultDisplay.getMetrics(displayMetrics)
        }

        return mapOf(
            "brand" to Build.BRAND,
            "model" to Build.MODEL,
            "deviceType" to getDeviceType(),
            "screenWidth" to displayMetrics.widthPixels,
            "screenHeight" to displayMetrics.heightPixels,
            "pixelRatio" to displayMetrics.density,
            "windowWidth" to displayMetrics.widthPixels,
            "windowHeight" to displayMetrics.heightPixels,
            "statusBarHeight" to getStatusBarHeight(),
            "navigationBarHeight" to getNavigationBarHeight()
        )
    }

    /**
     * 获取设备类型
     */
    private fun getDeviceType(): String {
        return when {
            Build.MODEL.contains("Tablet") || Build.MODEL.contains("Pad") -> "tablet"
            else -> "phone"
        }
    }

    /**
     * 获取 APP 版本信息
     */
    fun getAppVersion(): String {
        return try {
            val packageInfo = context.packageManager.getPackageInfo(context.packageName, 0)
            packageInfo.versionName ?: "1.0.0"
        } catch (e: PackageManager.NameNotFoundException) {
            "1.0.0"
        }
    }

    /**
     * 获取状态栏高度
     */
    fun getStatusBarHeight(): Int {
        val resourceId = context.resources.getIdentifier("status_bar_height", "dimen", "android")
        return if (resourceId > 0) {
            context.resources.getDimensionPixelSize(resourceId)
        } else {
            0
        }
    }

    /**
     * 获取导航栏高度
     */
    fun getNavigationBarHeight(): Int {
        val resourceId = context.resources.getIdentifier("navigation_bar_height", "dimen", "android")
        return if (resourceId > 0) {
            context.resources.getDimensionPixelSize(resourceId)
        } else {
            0
        }
    }

    /**
     * 获取内存信息
     */
    fun getMemoryInfo(): Map<String, Long> {
        val activityManager = context.getSystemService(Context.ACTIVITY_SERVICE) as ActivityManager
        val memoryInfo = ActivityManager.MemoryInfo()
        activityManager.getMemoryInfo(memoryInfo)

        return mapOf(
            "totalMem" to memoryInfo.totalMem,
            "availMem" to memoryInfo.availMem,
            "lowMemory" to if (memoryInfo.lowMemory) 1L else 0L
        )
    }

    /**
     * 获取 CPU 信息
     */
    fun getCpuInfo(): String {
        return try {
            val reader = BufferedReader(FileReader("/proc/cpuinfo"))
            val line = reader.readLine()
            reader.close()
            line
        } catch (e: IOException) {
            "Unknown"
        }
    }

    /**
     * 获取磁盘空间
     */
    fun getStorageInfo(): Map<String, Long> {
        val stat = StatFs(Environment.getDataDirectory().path)
        val blockSize = stat.blockSizeLong
        val totalBlocks = stat.blockCountLong
        val availableBlocks = stat.availableBlocksLong

        return mapOf(
            "totalSpace" to totalBlocks * blockSize,
            "freeSpace" to availableBlocks * blockSize
        )
    }

    /**
     * 检测屏幕方向
     */
    fun getScreenOrientation(): String {
        val displayMetrics = context.resources.displayMetrics
        return if (displayMetrics.widthPixels > displayMetrics.heightPixels) {
            "landscape"
        } else {
            "portrait"
        }
    }

    /**
     * 设置屏幕亮度
     */
    fun setScreenBrightness(brightness: Float) {
        if (context is Activity) {
            val layoutParams = context.window.attributes
            layoutParams.screenBrightness = brightness.coerceIn(0.01f, 1.0f)
            context.window.attributes = layoutParams
        }
    }

    /**
     * 获取设备唯一 ID
     */
    fun getDeviceId(): String {
        return Settings.Secure.getString(context.contentResolver, Settings.Secure.ANDROID_ID)
    }

    /**
     * 检测是否开启 GPS
     */
    fun isLocationEnabled(): Boolean {
        val locationMode = Settings.Secure.getInt(
            context.contentResolver,
            Settings.Secure.LOCATION_MODE,
            Settings.Secure.LOCATION_MODE_OFF
        )
        return locationMode != Settings.Secure.LOCATION_MODE_OFF
    }

    /**
     * 获取已安装应用列表
     */
    fun getInstalledApps(): List<Map<String, Any>> {
        return context.packageManager.getInstalledApplications(PackageManager.GET_META_DATA)
            .map { appInfo ->
                mapOf(
                    "packageName" to appInfo.packageName,
                    "appName" to appInfo.loadLabel(context.packageManager).toString()
                )
            }
    }
}

/**
 * 系统信息更新监听器
 */
interface SystemInfoListener {
    fun onMemoryLow()
    fun onScreenRotated(orientation: String)
}

/**
 * 系统 API 管理器
 */
object SystemManager {
    private val listeners = mutableListOf<SystemInfoListener>()

    fun addListener(listener: SystemInfoListener) {
        listeners.add(listener)
    }

    fun removeListener(listener: SystemInfoListener) {
        listeners.remove(listener)
    }
}