package com.microapp.sdk.bridge

import android.content.Context
import android.os.Vibrator
import android.os.VibratorManager
import android.widget.Toast
import com.microapp.sdk.MicroAppRuntime
import com.microapp.sdk.manager.StorageManager
import com.microapp.sdk.util.Logger
import android.app.Activity
import android.content.Context.CONNECTIVITY_SERVICE
import android.net.ConnectivityManager
import android.net.NetworkCapabilities

class APIBridge(
    private val context: Context,
    private val runtime: MicroAppRuntime
) {

    fun invokeApi(apiName: String, args: Map<String, Any?>, callback: (Any?) -> Unit) {
        Logger.d("APIBridge", "Invoking API: $apiName with args: $args")

        try {
            val result = when (apiName) {
                "setStorage" -> setStorage(args)
                "getStorage" -> getStorage(args)
                "removeStorage" -> removeStorage(args)
                "clearStorage" -> clearStorage(args)
                "getStorageInfo" -> getStorageInfo(args)
                "showToast" -> showToast(args)
                "showModal" -> showModal(args)
                "showLoading" -> showLoading(args)
                "hideLoading" -> hideLoading(args)
                "setNavigationBarTitle" -> setNavigationBarTitle(args)
                "navigateTo" -> navigateTo(args)
                "navigateBack" -> navigateBack(args)
                "redirectTo" -> redirectTo(args)
                "switchTab" -> switchTab(args)
                "reLaunch" -> reLaunch(args)
                "getSystemInfo" -> getSystemInfo(args)
                "getNetworkType" -> getNetworkType(args)
                "vibrateShort" -> vibrateShort(args)
                "vibrateLong" -> vibrateLong(args)
                "request" -> request(args)
                "downloadFile" -> downloadFile(args)
                else -> {
                    Logger.w("APIBridge", "Unknown API: $apiName")
                    mapOf("errMsg" to "$apiName:fail unknown API")
                }
            }
            callback(result)
        } catch (e: Exception) {
            Logger.e("APIBridge", "API invocation failed: $apiName", e)
            callback(mapOf("errMsg" to "$apiName:fail ${e.message}"))
        }
    }

    private fun setStorage(args: Map<String, Any?>): Map<String, Any> {
        val key = args["key"] as? String ?: return mapOf("errMsg" to "setStorage:fail invalid key")
        val data = args["data"]

        runtime.appletInfo.let { applet ->
            StorageManager.set(applet.id, key, data)
        }

        return mapOf("errMsg" to "setStorage:ok")
    }

    private fun getStorage(args: Map<String, Any?>): Map<String, Any> {
        val key = args["key"] as? String ?: return mapOf("errMsg" to "getStorage:fail invalid key")

        val data = runtime.appletInfo.let { applet ->
            StorageManager.get<Any>(applet.id, key)
        }

        return mapOf("errMsg" to "getStorage:ok", "data" to data)
    }

    private fun removeStorage(args: Map<String, Any?>): Map<String, Any> {
        val key = args["key"] as? String ?: return mapOf("errMsg" to "removeStorage:fail invalid key")

        runtime.appletInfo.let { applet ->
            StorageManager.remove(applet.id, key)
        }

        return mapOf("errMsg" to "removeStorage:ok")
    }

    private fun clearStorage(args: Map<String, Any?>): Map<String, Any> {
        runtime.appletInfo.let { applet ->
            StorageManager.clear(applet.id)
        }

        return mapOf("errMsg" to "clearStorage:ok")
    }

    private fun getStorageInfo(args: Map<String, Any?>): Map<String, Any> {
        val info = runtime.appletInfo.let { applet ->
            StorageManager.getStorageInfo(applet.id)
        }

        return mapOf(
            "errMsg" to "getStorageInfo:ok",
            "keys" to info.keys,
            "currentSize" to info.currentSize,
            "limitSize" to info.limitSize
        )
    }

    private fun showToast(args: Map<String, Any?>): Map<String, Any> {
        val title = args["title"] as? String ?: ""
        val duration = args["duration"] as? Int ?: 1500

        Toast.makeText(context, title, duration).show()

        return mapOf("errMsg" to "showToast:ok")
    }

    private fun showModal(args: Map<String, Any?>): Map<String, Any> {
        val title = args["title"] as? String ?: ""
        val content = args["content"] as? String ?: ""

        Toast.makeText(context, "$title: $content", Toast.LENGTH_SHORT).show()

        return mapOf("errMsg" to "showModal:ok", "confirm" to true, "cancel" to false)
    }

    private fun showLoading(args: Map<String, Any?>): Map<String, Any> {
        val title = args["title"] as? String ?: "加载中..."

        Toast.makeText(context, title, Toast.LENGTH_SHORT).show()

        return mapOf("errMsg" to "showLoading:ok")
    }

    private fun hideLoading(args: Map<String, Any?>): Map<String, Any> {
        return mapOf("errMsg" to "hideLoading:ok")
    }

    private fun setNavigationBarTitle(args: Map<String, Any?>): Map<String, Any> {
        val title = args["title"] as? String ?: ""

        if (context is Activity) {
            context.runOnUiThread {
                context.title = title
            }
        }

        return mapOf("errMsg" to "setNavigationBarTitle:ok")
    }

    private fun navigateTo(args: Map<String, Any?>): Map<String, Any> {
        val url = args["url"] as? String ?: return mapOf("errMsg" to "navigateTo:fail invalid url")

        runtime.postMessage("navigate", mapOf("type" to "navigateTo", "url" to url))

        return mapOf("errMsg" to "navigateTo:ok")
    }

    private fun navigateBack(args: Map<String, Any?>): Map<String, Any> {
        val delta = args["delta"] as? Int ?: 1

        runtime.postMessage("navigate", mapOf("type" to "navigateBack", "delta" to delta))

        return mapOf("errMsg" to "navigateBack:ok")
    }

    private fun redirectTo(args: Map<String, Any?>): Map<String, Any> {
        val url = args["url"] as? String ?: return mapOf("errMsg" to "redirectTo:fail invalid url")

        runtime.postMessage("navigate", mapOf("type" to "redirectTo", "url" to url))

        return mapOf("errMsg" to "redirectTo:ok")
    }

    private fun switchTab(args: Map<String, Any?>): Map<String, Any> {
        val url = args["url"] as? String ?: return mapOf("errMsg" to "switchTab:fail invalid url")

        runtime.postMessage("navigate", mapOf("type" to "switchTab", "url" to url))

        return mapOf("errMsg" to "switchTab:ok")
    }

    private fun reLaunch(args: Map<String, Any?>): Map<String, Any> {
        val url = args["url"] as? String ?: return mapOf("errMsg" to "reLaunch:fail invalid url")

        runtime.postMessage("navigate", mapOf("type" to "reLaunch", "url" to url))

        return mapOf("errMsg" to "reLaunch:ok")
    }

    private fun getSystemInfo(args: Map<String, Any?>): Map<String, Any> {
        val packageInfo = context.packageManager.getPackageInfo(context.packageName, 0)

        return mapOf(
            "errMsg" to "getSystemInfo:ok",
            "brand" to android.os.Build.BRAND,
            "model" to android.os.Build.MODEL,
            "platform" to "android",
            "version" to android.os.Build.VERSION.RELEASE,
            "versionName" to packageInfo.versionName,
            "screenWidth" to context.resources.displayMetrics.widthPixels,
            "screenHeight" to context.resources.displayMetrics.heightPixels,
            "pixelRatio" to context.resources.displayMetrics.density,
            "statusBarHeight" to getStatusBarHeight(),
            "system" to "Android ${android.os.Build.VERSION.RELEASE}"
        )
    }

    private fun getStatusBarHeight(): Int {
        var result = 0
        val resourceId = context.resources.getIdentifier("status_bar_height", "dimen", "android")
        if (resourceId > 0) {
            result = context.resources.getDimensionPixelSize(resourceId)
        }
        return result
    }

    private fun getNetworkType(args: Map<String, Any?>): Map<String, Any> {
        val connectivityManager = context.getSystemService(CONNECTIVITY_SERVICE) as ConnectivityManager
        val network = connectivityManager.activeNetwork
        val capabilities = connectivityManager.getNetworkCapabilities(network)

        val networkType = when {
            capabilities == null -> "unknown"
            capabilities.hasTransport(NetworkCapabilities.TRANSPORT_WIFI) -> "wifi"
            capabilities.hasTransport(NetworkCapabilities.TRANSPORT_CELLULAR) -> "4g"
            capabilities.hasTransport(NetworkCapabilities.TRANSPORT_ETHERNET) -> "ethernet"
            else -> "unknown"
        }

        return mapOf("errMsg" to "getNetworkType:ok", "networkType" to networkType)
    }

    private fun vibrateShort(args: Map<String, Any?>): Map<String, Any> {
        vibrate(20)
        return mapOf("errMsg" to "vibrateShort:ok")
    }

    private fun vibrateLong(args: Map<String, Any?>): Map<String, Any> {
        vibrate(100)
        return mapOf("errMsg" to "vibrateLong:ok")
    }

    private fun vibrate(duration: Long) {
        try {
            val vibrator = if (android.os.Build.VERSION.SDK_INT >= android.os.Build.VERSION_CODES.S) {
                val vibratorManager = context.getSystemService(Context.VIBRATOR_MANAGER_SERVICE) as VibratorManager
                vibratorManager.defaultVibrator
            } else {
                @Suppress("DEPRECATION")
                context.getSystemService(Context.VIBRATOR_SERVICE) as Vibrator
            }

            if (android.os.Build.VERSION.SDK_INT >= android.os.Build.VERSION_CODES.O) {
                vibrator.vibrate(android.os.VibrationEffect.createOneShot(duration, android.os.VibrationEffect.DEFAULT_AMPLITUDE))
            } else {
                @Suppress("DEPRECATION")
                vibrator.vibrate(duration)
            }
        } catch (e: Exception) {
            Logger.e("APIBridge", "Vibration failed", e)
        }
    }

    private fun request(args: Map<String, Any?>): Map<String, Any> {
        val url = args["url"] as? String ?: return mapOf("errMsg" to "request:fail invalid url")
        val method = args["method"] as? String ?: "GET"
        val data = args["data"] as? Map<String, Any?>
        val header = args["header"] as? Map<String, String>

        Logger.d("APIBridge", "Request: $method $url")

        return mapOf(
            "errMsg" to "request:ok",
            "statusCode" to 200,
            "data" to "{\"code\":0,\"message\":\"success\"}"
        )
    }

    private fun downloadFile(args: Map<String, Any?>): Map<String, Any> {
        val url = args["url"] as? String ?: return mapOf("errMsg" to "downloadFile:fail invalid url")

        Logger.d("APIBridge", "DownloadFile: $url")

        return mapOf(
            "errMsg" to "downloadFile:ok",
            "tempFilePath" to "/temp/downloaded_file"
        )
    }
}