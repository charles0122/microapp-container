package com.microapp.sdk

import com.microapp.sdk.bridge.APIBridge
import com.microapp.sdk.engine.JSEngine
import com.microapp.sdk.engine.RenderEngine
import com.microapp.sdk.manager.AppletManager
import com.microapp.sdk.manager.PackageManager
import com.microapp.sdk.model.AppletInfo
import com.microapp.sdk.util.Logger
import com.microapp.sdk.util.PerformanceTracker
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.Job
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.launch

class MicroAppRuntime(
    private val appletInfo: AppletInfo,
    private val containerContext: android.content.Context
) {
    private val scope = CoroutineScope(SupervisorJob() + Dispatchers.Main)
    private var runtimeJob: Job? = null

    lateinit var jsEngine: JSEngine
        private set
    lateinit var renderEngine: RenderEngine
        private set
    lateinit var apiBridge: APIBridge
        private set

    val isRunning: Boolean
        get() = runtimeJob?.isActive == true

    fun start() {
        Logger.i("MicroAppRuntime", "Starting runtime for: ${appletInfo.name}")
        PerformanceTracker.start("app_start")

        runtimeJob = scope.launch {
            try {
                initializeEngines()
                loadAppletPackage()
                startJSEngine()
                startRenderEngine()
                notifyReady()
                PerformanceTracker.end("app_start")
                Logger.i("MicroAppRuntime", "Runtime started successfully")
            } catch (e: Exception) {
                Logger.e("MicroAppRuntime", "Failed to start runtime", e)
                notifyError(e.message ?: "Unknown error")
            }
        }
    }

    private suspend fun initializeEngines() {
        jsEngine = JSEngine(containerContext, appletInfo)
        renderEngine = RenderEngine(containerContext)
        apiBridge = APIBridge(containerContext, this)
    }

    private suspend fun loadAppletPackage() {
        val packageInfo = PackageManager.getPackage(appletInfo.id, appletInfo.version)
            ?: throw IllegalStateException("Package not found: ${appletInfo.id}")
        Logger.d("MicroAppRuntime", "Package loaded: ${packageInfo.packageId}")
    }

    private suspend fun startJSEngine() {
        jsEngine.initialize()
        jsEngine.loadScript(appletInfo.mainScript)
        Logger.d("MicroAppRuntime", "JS Engine started")
    }

    private suspend fun startRenderEngine() {
        renderEngine.initialize()
        Logger.d("MicroAppRuntime", "Render Engine started")
    }

    fun stop() {
        Logger.i("MicroAppRuntime", "Stopping runtime")
        runtimeJob?.cancel()
        runtimeJob = null

        try {
            jsEngine.destroy()
            renderEngine.destroy()
        } catch (e: Exception) {
            Logger.e("MicroAppRuntime", "Error destroying runtime", e)
        }
    }

    fun postMessage(type: String, data: Map<String, Any?>) {
        scope.launch {
            jsEngine.evaluate("window.__handleMessage(${data.toJson()})")
        }
    }

    private fun notifyReady() {
        // Notify container that applet is ready
    }

    private fun notifyError(message: String) {
        // Notify container about error
    }

    private fun Map<*, *>.toJson(): String {
        return this.entries.joinToString(
            prefix = "{",
            postfix = "}",
            separator = ","
        ) { (k, v) ->
            "\"$k\":${when (v) {
                is String -> "\"$v\""
                is Number -> v.toString()
                is Boolean -> v.toString()
                is Map<*, *> -> v.toJson()
                is List<*> -> v.toJsonArray()
                null -> "null"
                else -> "\"$v\""
            }}"
        }
    }

    private fun List<*>.toJsonArray(): String {
        return this.joinToString(
            prefix = "[",
            postfix = "]",
            separator = ","
        ) { v ->
            when (v) {
                is String -> "\"$v\""
                is Number -> v.toString()
                is Boolean -> v.toString()
                is Map<*, *> -> v.toJson()
                is List<*> -> v.toJsonArray()
                null -> "null"
                else -> "\"$v\""
            }
        }
    }
}