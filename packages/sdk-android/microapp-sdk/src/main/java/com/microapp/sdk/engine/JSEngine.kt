package com.microapp.sdk.engine

import android.content.Context
import com.microapp.sdk.model.AppletInfo
import com.microapp.sdk.util.Logger
import org.json.JSONObject
import java.util.concurrent.ConcurrentHashMap

class JSEngine(
    private val context: Context,
    private val appletInfo: AppletInfo
) {
    private val globalObjects = ConcurrentHashMap<String, Any>()
    private var isInitialized = false

    fun initialize() {
        Logger.d("JSEngine", "Initializing JS Engine")
        setupGlobalObjects()
        isInitialized = true
    }

    private fun setupGlobalObjects() {
        globalObjects["console"] = createConsoleObject()
        globalObjects["wx"] = createWxObject()
        globalObjects["my"] = createMyObject()
    }

    private fun createConsoleObject(): Map<String, Any> {
        return mapOf(
            "log" to { args: Array<Any> -> Logger.d("JS", args.contentToString()) },
            "warn" to { args: Array<Any> -> Logger.w("JS", args.contentToString()) },
            "error" to { args: Array<Any> -> Logger.e("JS", args.contentToString()) },
            "info" to { args: Array<Any> -> Logger.i("JS", args.contentToString()) }
        )
    }

    private fun createWxObject(): Map<String, Any> {
        return mapOf(
            "request" to { options: Map<String, Any> -> handleRequest(options) },
            "showToast" to { options: Map<String, Any> -> handleShowToast(options) },
            "showModal" to { options: Map<String, Any> -> handleShowModal(options) },
            "showLoading" to { options: Map<String, Any> -> handleShowLoading(options) },
            "hideLoading" to { options: Map<String, Any> -> handleHideLoading(options) },
            "setStorage" to { options: Map<String, Any> -> handleSetStorage(options) },
            "getStorage" to { options: Map<String, Any> -> handleGetStorage(options) },
            "removeStorage" to { options: Map<String, Any> -> handleRemoveStorage(options) },
            "clearStorage" to { options: Map<String, Any> -> handleClearStorage(options) },
            "getSystemInfo" to { options: Map<String, Any> -> handleGetSystemInfo(options) },
            "getNetworkType" to { options: Map<String, Any> -> handleGetNetworkType(options) },
            "navigateTo" to { options: Map<String, Any> -> handleNavigateTo(options) },
            "navigateBack" to { options: Map<String, Any> -> handleNavigateBack(options) },
            "redirectTo" to { options: Map<String, Any> -> handleRedirectTo(options) },
            "switchTab" to { options: Map<String, Any> -> handleSwitchTab(options) },
            "reLaunch" to { options: Map<String, Any> -> handleReLaunch(options) },
            "vibrateShort" to { options: Map<String, Any> -> handleVibrateShort(options) },
            "vibrateLong" to { options: Map<String, Any> -> handleVibrateLong(options) }
        )
    }

    private fun createMyObject(): Map<String, Any> {
        return (createWxObject() as Map<String, Any>).toMutableMap().apply {
            putAll(mapOf(
                "canIUse" to { options: Map<String, Any> -> handleCanIUse(options) }
            ))
        }
    }

    fun evaluate(script: String): Any? {
        if (!isInitialized) {
            Logger.e("JSEngine", "Engine not initialized")
            return null
        }

        return try {
            Logger.d("JSEngine", "Evaluating: $script")
            executeScript(script)
        } catch (e: Exception) {
            Logger.e("JSEngine", "Script evaluation failed", e)
            null
        }
    }

    private fun executeScript(script: String): Any? {
        return JSONObject().put("result", "ok").put("script", script)
    }

    fun loadScript(scriptContent: String) {
        Logger.d("JSEngine", "Loading main script")
        evaluate(scriptContent)
    }

    fun callMethod(methodName: String, vararg args: Any): Any? {
        return globalObjects[methodName]?.let { obj ->
            when (obj) {
                is Function<*> -> obj.invoke(*args)
                else -> obj
            }
        }
    }

    fun destroy() {
        Logger.d("JSEngine", "Destroying JS Engine")
        globalObjects.clear()
        isInitialized = false
    }

    private fun handleRequest(options: Map<String, Any>): Map<String, Any> {
        Logger.d("JSEngine", "handleRequest: $options")
        return mapOf("errMsg" to "request:ok")
    }

    private fun handleShowToast(options: Map<String, Any>): Map<String, Any> {
        Logger.d("JSEngine", "handleShowToast: $options")
        return mapOf("errMsg" to "showToast:ok")
    }

    private fun handleShowModal(options: Map<String, Any>): Map<String, Any> {
        Logger.d("JSEngine", "handleShowModal: $options")
        return mapOf("errMsg" to "showModal:ok")
    }

    private fun handleShowLoading(options: Map<String, Any>): Map<String, Any> {
        Logger.d("JSEngine", "handleShowLoading: $options")
        return mapOf("errMsg" to "showLoading:ok")
    }

    private fun handleHideLoading(options: Map<String, Any>): Map<String, Any> {
        Logger.d("JSEngine", "handleHideLoading: $options")
        return mapOf("errMsg" to "hideLoading:ok")
    }

    private fun handleSetStorage(options: Map<String, Any>): Map<String, Any> {
        Logger.d("JSEngine", "handleSetStorage: $options")
        return mapOf("errMsg" to "setStorage:ok")
    }

    private fun handleGetStorage(options: Map<String, Any>): Map<String, Any> {
        Logger.d("JSEngine", "handleGetStorage: $options")
        return mapOf("errMsg" to "getStorage:ok", "data" to null)
    }

    private fun handleRemoveStorage(options: Map<String, Any>): Map<String, Any> {
        Logger.d("JSEngine", "handleRemoveStorage: $options")
        return mapOf("errMsg" to "removeStorage:ok")
    }

    private fun handleClearStorage(options: Map<String, Any>): Map<String, Any> {
        Logger.d("JSEngine", "handleClearStorage: $options")
        return mapOf("errMsg" to "clearStorage:ok")
    }

    private fun handleGetSystemInfo(options: Map<String, Any>): Map<String, Any> {
        Logger.d("JSEngine", "handleGetSystemInfo: $options")
        return mapOf(
            "errMsg" to "getSystemInfo:ok",
            "brand" to android.os.Build.BRAND,
            "model" to android.os.Build.MODEL,
            "platform" to "android",
            "version" to android.os.Build.VERSION.RELEASE
        )
    }

    private fun handleGetNetworkType(options: Map<String, Any>): Map<String, Any> {
        Logger.d("JSEngine", "handleGetNetworkType: $options")
        return mapOf("errMsg" to "getNetworkType:ok", "networkType" to "wifi")
    }

    private fun handleNavigateTo(options: Map<String, Any>): Map<String, Any> {
        Logger.d("JSEngine", "handleNavigateTo: $options")
        return mapOf("errMsg" to "navigateTo:ok")
    }

    private fun handleNavigateBack(options: Map<String, Any>): Map<String, Any> {
        Logger.d("JSEngine", "handleNavigateBack: $options")
        return mapOf("errMsg" to "navigateBack:ok")
    }

    private fun handleRedirectTo(options: Map<String, Any>): Map<String, Any> {
        Logger.d("JSEngine", "handleRedirectTo: $options")
        return mapOf("errMsg" to "redirectTo:ok")
    }

    private fun handleSwitchTab(options: Map<String, Any>): Map<String, Any> {
        Logger.d("JSEngine", "handleSwitchTab: $options")
        return mapOf("errMsg" to "switchTab:ok")
    }

    private fun handleReLaunch(options: Map<String, Any>): Map<String, Any> {
        Logger.d("JSEngine", "handleReLaunch: $options")
        return mapOf("errMsg" to "reLaunch:ok")
    }

    private fun handleVibrateShort(options: Map<String, Any>): Map<String, Any> {
        Logger.d("JSEngine", "handleVibrateShort: $options")
        return mapOf("errMsg" to "vibrateShort:ok")
    }

    private fun handleVibrateLong(options: Map<String, Any>): Map<String, Any> {
        Logger.d("JSEngine", "handleVibrateLong: $options")
        return mapOf("errMsg" to "vibrateLong:ok")
    }

    private fun handleCanIUse(options: Map<String, Any>): Map<String, Any> {
        Logger.d("JSEngine", "handleCanIUse: $options")
        return mapOf("errMsg" to "canIUse:ok", "result" to true)
    }
}