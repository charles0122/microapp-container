package com.microapp.sdk.util

import android.os.SystemClock

object PerformanceTracker {
    private val startTimes = mutableMapOf<String, Long>()
    private val endTimes = mutableMapOf<String, Long>()
    private val durations = mutableMapOf<String, Long>()

    fun start(label: String) {
        val currentTime = SystemClock.elapsedRealtime()
        startTimes[label] = currentTime
        Logger.d("Performance", "Start: $label at $currentTime")
    }

    fun end(label: String) {
        val currentTime = SystemClock.elapsedRealtime()
        val startTime = startTimes[label]

        if (startTime != null) {
            val duration = currentTime - startTime
            endTimes[label] = currentTime
            durations[label] = duration
            Logger.d("Performance", "End: $label took ${duration}ms")
        } else {
            Logger.w("Performance", "No start time found for: $label")
        }
    }

    fun getDuration(label: String): Long? {
        return durations[label]
    }

    fun getAllDurations(): Map<String, Long> {
        return durations.toMap()
    }

    fun clear() {
        startTimes.clear()
        endTimes.clear()
        durations.clear()
        Logger.d("Performance", "Performance data cleared")
    }

    fun clear(label: String) {
        startTimes.remove(label)
        endTimes.remove(label)
        durations.remove(label)
        Logger.d("Performance", "Performance data cleared for: $label")
    }

    fun recordFrameRender(durationMs: Long) {
        Logger.d("Performance", "Frame rendered in ${durationMs}ms")
    }

    fun recordJSBridgeCall(durationMs: Long) {
        Logger.d("Performance", "JS Bridge call took ${durationMs}ms")
    }

    fun recordNetworkRequest(durationMs: Long, success: Boolean) {
        Logger.d("Performance", "Network request took ${durationMs}ms, success: $success")
    }

    fun getMemoryUsage(): Long {
        val runtime = Runtime.getRuntime()
        val usedMemory = runtime.totalMemory() - runtime.freeMemory()
        return usedMemory / (1024 * 1024)
    }

    fun logMemoryUsage() {
        val usedMemory = getMemoryUsage()
        val totalMemory = Runtime.getRuntime().totalMemory() / (1024 * 1024)
        Logger.d("Performance", "Memory: ${usedMemory}MB used / ${totalMemory}MB total")
    }
}