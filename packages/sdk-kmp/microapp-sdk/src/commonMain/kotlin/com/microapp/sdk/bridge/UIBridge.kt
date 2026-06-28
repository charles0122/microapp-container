package com.microapp.sdk.bridge

import com.microapp.sdk.logger.Logger

/**
 * UI Bridge - Provides access to UI operations
 */
class UIBridge(private val appletId: String) {
    
    private val logger = Logger("UIBridge[$appletId]")
    
    /**
     * Show a toast message
     */
    suspend fun showToast(title: String, icon: String? = null, duration: Long = 2000) {
        logger.debug("showToast: $title, duration: $duration")
        // Platform-specific implementation
        showToastImpl(title, icon, duration)
    }
    
    /**
     * Show a modal dialog
     */
    suspend fun showModal(
        title: String,
        content: String,
        confirmText: String = "确定",
        cancelText: String = "取消"
    ): Boolean {
        logger.debug("showModal: $title")
        return showModalImpl(title, content, confirmText, cancelText)
    }
    
    /**
     * Show loading indicator
     */
    suspend fun showLoading(title: String = "加载中...") {
        logger.debug("showLoading: $title")
        showLoadingImpl(title)
    }
    
    /**
     * Hide loading indicator
     */
    suspend fun hideLoading() {
        logger.debug("hideLoading")
        hideLoadingImpl()
    }
    
    /**
     * Set navigation bar title
     */
    suspend fun setNavigationBarTitle(title: String) {
        logger.debug("setNavigationBarTitle: $title")
        setNavigationBarTitleImpl(title)
    }
    
    /**
     * Show action sheet
     */
    suspend fun showActionSheet(
        title: String? = null,
        itemList: List<String>
    ): Int? {
        logger.debug("showActionSheet: $title")
        return showActionSheetImpl(title, itemList)
    }
    
    // Platform-specific implementations
    private suspend fun showToastImpl(title: String, icon: String?, duration: Long) {
        // Override in platform-specific implementations
    }
    
    private suspend fun showModalImpl(
        title: String,
        content: String,
        confirmText: String,
        cancelText: String
    ): Boolean {
        // Override in platform-specific implementations
        return true
    }
    
    private suspend fun showLoadingImpl(title: String) {
        // Override in platform-specific implementations
    }
    
    private suspend fun hideLoadingImpl() {
        // Override in platform-specific implementations
    }
    
    private suspend fun setNavigationBarTitleImpl(title: String) {
        // Override in platform-specific implementations
    }
    
    private suspend fun showActionSheetImpl(title: String?, itemList: List<String>): Int? {
        // Override in platform-specific implementations
        return null
    }
}
