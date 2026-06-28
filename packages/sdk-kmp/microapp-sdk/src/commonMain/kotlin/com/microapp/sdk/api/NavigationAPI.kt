package com.microapp.sdk.api

/**
 * Navigation API interface
 */
interface NavigationAPI {
    /**
     * Navigate to a page
     * @param url Target page URL
     * @param params Query parameters
     */
    suspend fun navigateTo(url: String, params: Map<String, String>? = null)
    
    /**
     * Navigate back
     * @param delta Number of pages to go back
     */
    suspend fun navigateBack(delta: Int = 1)
    
    /**
     * Redirect to a page (replace current page in stack)
     * @param url Target page URL
     */
    suspend fun redirectTo(url: String)
    
    /**
     * Switch to a tab bar page
     * @param url Tab page URL
     */
    suspend fun switchTab(url: String)
    
    /**
     * Relaunch to a page (clear all pages)
     * @param url Target page URL
     */
    suspend fun reLaunch(url: String)
}

/**
 * Navigation event types
 */
enum class NavigationEvent {
    ON_SHOW,
    ON_HIDE,
    ON_BACK_BUTTON
}

/**
 * Navigation lifecycle callback
 */
interface NavigationLifecycleCallback {
    fun onShow()
    fun onHide()
    fun onReady()
}
