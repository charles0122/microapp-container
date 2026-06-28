package com.microapp.sdk.api

/**
 * UI API interface
 */
interface UIAPI {
    /**
     * Show toast message
     * @param title Toast content
     * @param icon Icon type (success, loading, error)
     * @param duration Display duration in milliseconds
     */
    suspend fun showToast(title: String, icon: String? = null, duration: Long = 2000)
    
    /**
     * Show modal dialog
     * @param title Dialog title
     * @param content Dialog content
     * @param confirmText Confirm button text
     * @param cancelText Cancel button text
     * @return true if user confirmed, false otherwise
     */
    suspend fun showModal(
        title: String,
        content: String,
        confirmText: String = "确定",
        cancelText: String = "取消"
    ): Boolean
    
    /**
     * Show loading indicator
     * @param title Loading title
     */
    suspend fun showLoading(title: String = "加载中...")
    
    /**
     * Hide loading indicator
     */
    suspend fun hideLoading()
    
    /**
     * Set navigation bar title
     * @param title New title
     */
    suspend fun setNavigationBarTitle(title: String)
    
    /**
     * Set navigation bar color
     * @param backgroundColor Background color (hex)
     * @param textColor Text color (hex)
     */
    suspend fun setNavigationBarColor(backgroundColor: String, textColor: String)
    
    /**
     * Show action sheet
     * @param title Sheet title
     * @param itemList List of item texts
     * @return Selected item index, null if cancelled
     */
    suspend fun showActionSheet(title: String? = null, itemList: List<String>): Int?
}

/**
 * Toast icon types
 */
object ToastIcon {
    const val SUCCESS = "success"
    const val LOADING = "loading"
    const val ERROR = "error"
    const val NONE = "none"
}
