package com.microapp.sdk.bridge

import android.content.Context
import com.microapp.sdk.MicroAppRuntime
import com.microapp.sdk.util.Logger

class EventBridge(
    private val context: Context,
    private val runtime: MicroAppRuntime
) {
    private val eventListeners = mutableMapOf<String, MutableList<(Map<String, Any?>) -> Unit>>()

    fun on(eventName: String, callback: (Map<String, Any?>) -> Unit) {
        Logger.d("EventBridge", "Registering event listener: $eventName")

        eventListeners.getOrPut(eventName) { mutableListOf() }.add(callback)
    }

    fun off(eventName: String, callback: ((Map<String, Any?>) -> Unit)? = null) {
        Logger.d("EventBridge", "Unregistering event listener: $eventName")

        if (callback == null) {
            eventListeners.remove(eventName)
        } else {
            eventListeners[eventName]?.remove(callback)
        }
    }

    fun emit(eventName: String, data: Map<String, Any?> = emptyMap()) {
        Logger.d("EventBridge", "Emitting event: $eventName with data: $data")

        val listeners = eventListeners[eventName]
        listeners?.forEach { listener ->
            try {
                listener(data)
            } catch (e: Exception) {
                Logger.e("EventBridge", "Event listener error: $eventName", e)
            }
        }

        runtime.postMessage("event", mapOf("type" to eventName, "data" to data))
    }

    fun emitToJs(eventName: String, data: Map<String, Any?>) {
        Logger.d("EventBridge", "Emitting event to JS: $eventName")

        runtime.postMessage("event", mapOf("type" to eventName, "data" to data))
    }

    fun registerSystemEvents() {
        on("containerReady") { data ->
            Logger.i("EventBridge", "Container ready")
        }

        on("pageReady") { data ->
            Logger.i("EventBridge", "Page ready")
        }

        on("shareAppMessage") { data ->
            Logger.i("EventBridge", "Share app message")
        }

        on("shareTimeline") { data ->
            Logger.i("EventBridge", "Share timeline")
        }
    }

    fun destroy() {
        Logger.d("EventBridge", "Destroying EventBridge")
        eventListeners.clear()
    }
}