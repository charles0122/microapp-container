package com.microapp.runtime.api

import android.content.Context
import android.os.Handler
import android.os.Looper
import android.util.Log
import java.io.BufferedInputStream
import java.io.InputStream
import java.io.OutputStream
import java.net.HttpURLConnection
import java.net.URL
import java.net.URLEncoder
import java.util.concurrent.ExecutorService
import java.util.concurrent.Executors

/**
 * 网络请求 API
 */
class NetworkAPI(private val context: Context) {

    companion object {
        private const val TAG = "NetworkAPI"
        private const val DEFAULT_TIMEOUT = 30000
    }

    private val executor: ExecutorService = Executors.newCachedThreadPool()
    private val handler = Handler(Looper.getMainLooper())

    /**
     * 发起 HTTP 请求
     */
    fun request(
        url: String,
        method: String = "GET",
        headers: Map<String, String>? = null,
        data: Any? = null,
        timeout: Int = DEFAULT_TIMEOUT,
        callback: ((NetworkResponse) -> Unit)? = null
    ): String? {
        var requestId: String? = null

        executor.execute {
            try {
                val connection = URL(url).openConnection() as HttpURLConnection
                connection.requestMethod = method
                connection.connectTimeout = timeout
                connection.readTimeout = timeout

                // 设置默认 header
                connection.setRequestProperty("Content-Type", "application/json")
                connection.setRequestProperty("Accept", "application/json")

                // 设置自定义 header
                headers?.forEach { (key, value) ->
                    connection.setRequestProperty(key, value)
                }

                // 写入请求数据
                if (data != null && (method == "POST" || method == "PUT")) {
                    connection.doOutput = true
                    val outputStream: OutputStream = connection.outputStream
                    outputStream.write(data.toString().toByteArray())
                    outputStream.flush()
                }

                val responseCode = connection.responseCode
                val responseHeaders = connection.headerFields
                val inputStream: InputStream = if (responseCode in 200..299) {
                    BufferedInputStream(connection.inputStream)
                } else {
                    BufferedInputStream(connection.errorStream)
                }

                val responseBody = inputStream.bufferedReader().use { it.readText() }
                inputStream.close()

                val response = NetworkResponse(
                    statusCode = responseCode,
                    headers = responseHeaders.mapValues { it.value.firstOrNull() ?: "" },
                    data = responseBody,
                    requestId = requestId
                )

                handler.post {
                    callback?.invoke(response)
                }

            } catch (e: Exception) {
                Log.e(TAG, "Request failed", e)
                handler.post {
                    callback?.invoke(
                        NetworkResponse(
                            statusCode = -1,
                            headers = emptyMap(),
                            data = null,
                            error = e.message,
                            requestId = requestId
                        )
                    )
                }
            }
        }

        return requestId
    }

    /**
     * 发起 GET 请求
     */
    fun get(
        url: String,
        headers: Map<String, String>? = null,
        callback: ((NetworkResponse) -> Unit)? = null
    ): String? {
        return request(url, "GET", headers, null, callback = callback)
    }

    /**
     * 发起 POST 请求
     */
    fun post(
        url: String,
        data: Any? = null,
        headers: Map<String, String>? = null,
        callback: ((NetworkResponse) -> Unit)? = null
    ): String? {
        return request(url, "POST", headers, data, callback = callback)
    }

    /**
     * 取消请求
     */
    fun cancelRequest(requestId: String) {
        // TODO: 实现请求取消逻辑
    }
}

/**
 * 网络响应
 */
data class NetworkResponse(
    val statusCode: Int,
    val headers: Map<String, String>,
    val data: String?,
    val error: String? = null,
    val requestId: String? = null
) {
    val isSuccess: Boolean
        get() = statusCode in 200..299 && error == null
}

/**
 * 文件下载管理器
 */
class DownloadManager(private val context: Context) {

    private val downloadTasks = mutableMapOf<String, DownloadTask>()

    /**
     * 下载文件
     */
    fun download(
        url: String,
        filePath: String,
        callback: ((DownloadProgress) -> Unit)? = null
    ): String {
        val taskId = "task_${System.currentTimeMillis()}"
        val task = DownloadTask(taskId, url, filePath, callback)
        downloadTasks[taskId] = task
        task.start()
        return taskId
    }

    /**
     * 取消下载
     */
    fun cancel(taskId: String) {
        downloadTasks[taskId]?.cancel()
        downloadTasks.remove(taskId)
    }
}

/**
 * 下载任务
 */
class DownloadTask(
    private val taskId: String,
    private val url: String,
    private val filePath: String,
    private val callback: ((DownloadProgress) -> Unit)?
) : Thread() {

    private var isCancelled = false

    fun cancel() {
        isCancelled = true
        interrupt()
    }

    override fun run() {
        try {
            // TODO: 实现文件下载逻辑
            callback?.invoke(DownloadProgress(taskId, 0, 100))
        } catch (e: Exception) {
            callback?.invoke(DownloadProgress(taskId, -1, 0, e.message))
        }
    }
}

/**
 * 下载进度
 */
data class DownloadProgress(
    val taskId: String,
    val progress: Int,
    val total: Int,
    val error: String? = null
)