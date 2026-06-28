package com.microapp.sdk.bridge

import android.widget.Toast
import androidx.appcompat.app.AlertDialog
import com.microapp.sdk.MicroAppSDK
import com.microapp.sdk.api.AppBaseInfo
import com.microapp.sdk.api.NetworkType
import com.microapp.sdk.api.SystemInfo
import com.microapp.sdk.platform.Platform
import android.content.Context
import android.view.Gravity

/**
 * Android-specific SystemBridge implementation
 */
class AndroidSystemBridge(appletId: String) : SystemBridge(appletId) {
    
    private val context: Context
        get() = com.microapp.sdk.storage.StorageManager.applicationContext
    
    override fun getSystemInfoImpl(): SystemInfo {
        val displayMetrics = context.resources.displayMetrics
        return SystemInfo(
            brand = android.os.Build.BRAND,
            model = android.os.Build.MODEL,
            system = "Android ${android.os.Build.VERSION.RELEASE}",
            version = android.os.Build.VERSION.SDK_INT.toString(),
            platform = "Android",
            screenWidth = displayMetrics.widthPixels,
            screenHeight = displayMetrics.heightPixels,
            statusBarHeight = getStatusBarHeight(),
            language = java.util.Locale.getDefault().language,
            pixelRatio = displayMetrics.density.toDouble()
        )
    }
    
    override fun getNetworkTypeImpl(): NetworkType {
        val connectivityManager = context.getSystemService(Context.CONNECTIVITY_SERVICE) 
            as android.net.ConnectivityManager
        val network = connectivityManager.activeNetwork ?: return NetworkType.NONE
        val capabilities = connectivityManager.getNetworkCapabilities(network) 
            ?: return NetworkType.UNKNOWN
        
        return when {
            capabilities.hasTransport(android.net.NetworkCapabilities.TRANSPORT_WIFI) -> NetworkType.WIFI
            capabilities.hasTransport(android.net.NetworkCapabilities.TRANSPORT_MOBILE) -> NetworkType.MOBILE
            else -> NetworkType.UNKNOWN
        }
    }
    
    override fun getAppBaseInfoImpl(): AppBaseInfo {
        val config = MicroAppSDK.getConfig()
        return AppBaseInfo(
            appId = config?.appId ?: "unknown",
            appName = "MicroApp",
            appVersion = "1.0.0",
            appLanguage = java.util.Locale.getDefault().language
        )
    }
    
    override fun setClipboardDataImpl(data: String) {
        val clipboard = context.getSystemService(Context.CLIPBOARD_SERVICE) as android.content.ClipboardManager
        val clip = android.content.ClipData.newPlainText("MicroApp", data)
        clipboard.setPrimaryClip(clip)
    }
    
    override fun getClipboardDataImpl(): String? {
        val clipboard = context.getSystemService(Context.CLIPBOARD_SERVICE) as android.content.ClipboardManager
        return clipboard.primaryClip?.getItemAt(0)?.text?.toString()
    }
    
    override fun setScreenBrightnessImpl(value: Double) {
        val window = (context as? android.app.Activity)?.window
        val layoutParams = window?.attributes
        layoutParams?.screenBrightness = value.toFloat()
        window?.attributes = layoutParams
    }
    
    override fun setKeepScreenOnImpl(keepOn: Boolean) {
        val window = (context as? android.app.Activity)?.window
        if (keepOn) {
            window?.addFlags(android.view.WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)
        } else {
            window?.clearFlags(android.view.WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)
        }
    }
    
    override fun vibrateImpl() {
        val vibrator = context.getSystemService(Context.VIBRATOR_SERVICE) as android.os.Vibrator
        if (android.os.Build.VERSION.SDK_INT >= android.os.Build.VERSION_CODES.O) {
            vibrator.vibrate(android.os.VibrationEffect.createOneShot(100, android.os.VibrationEffect.DEFAULT_AMPLITUDE))
        } else {
            @Suppress("DEPRECATION")
            vibrator.vibrate(100)
        }
    }
    
    private fun getStatusBarHeight(): Int {
        val resourceId = context.resources.getIdentifier("status_bar_height", "dimen", "android")
        return if (resourceId > 0) {
            context.resources.getDimensionPixelSize(resourceId)
        } else {
            0
        }
    }
}
