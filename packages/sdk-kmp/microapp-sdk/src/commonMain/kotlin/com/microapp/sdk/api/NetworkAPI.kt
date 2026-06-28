package com.microapp.sdk.api

/**
 * Network API interface
 */
interface NetworkAPI {
    /**
     * Make a network request
     * @param options Request options
     * @return Response
     */
    suspend fun request(options: RequestOptions): Response
    
    /**
     * Download file
     * @param url File URL
     * @param filePath Local file path to save
     */
    suspend fun downloadFile(url: String, filePath: String): DownloadResult
    
    /**
     * Upload file
     * @param url Upload URL
     * @param filePath Local file path
     * @param name Form field name
     */
    suspend fun uploadFile(url: String, filePath: String, name: String = "file"): UploadResult
}

/**
 * Request options
 */
data class RequestOptions(
    val url: String,
    val method: HttpMethod = HttpMethod.GET,
    val headers: Map<String, String>? = null,
    val data: Any? = null,
    val timeout: Long? = null
)

/**
 * HTTP methods
 */
enum class HttpMethod {
    GET,
    POST,
    PUT,
    DELETE,
    PATCH,
    HEAD,
    OPTIONS
}

/**
 * Response
 */
data class Response(
    val statusCode: Int,
    val data: String,
    val headers: Map<String, String>
) {
    fun isSuccess(): Boolean = statusCode in 200..299
    
    fun isRedirect(): Boolean = statusCode in 300..399
    
    fun isClientError(): Boolean = statusCode in 400..499
    
    fun isServerError(): Boolean = statusCode in 500..599
}

/**
 * Download result
 */
data class DownloadResult(
    val tempFilePath: String,
    val statusCode: Int
)

/**
 * Upload result
 */
data class UploadResult(
    val data: String,
    val statusCode: Int
)
