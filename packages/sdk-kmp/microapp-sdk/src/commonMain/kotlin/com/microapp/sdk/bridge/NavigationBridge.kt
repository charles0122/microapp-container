package com.microapp.sdk.bridge

import com.microapp.sdk.logger.Logger

/**
 * Navigation Bridge - Provides access to navigation operations
 */
class NavigationBridge(private val appletId: String) {
    
    private val logger = Logger("NavigationBridge[$appletId]")
    
    private val navigationStack = mutableListOf<String>()
    
    /**
     * Navigate to a page
     */
    suspend fun navigateTo(url: String, params: Map<String, String>? = null) {
        logger.debug("navigateTo: $url")
        val fullUrl = buildUrl(url, params)
        navigationStack.add(fullUrl)
        navigateToImpl(fullUrl)
    }
    
    /**
     * Navigate back
     */
    suspend fun navigateBack(delta: Int = 1) {
        logger.debug("navigateBack: $delta")
        repeat(delta) {
            if (navigationStack.isNotEmpty()) {
                navigationStack.removeAt(navigationStack.lastIndex)
            }
        }
        navigateBackImpl(delta)
    }
    
    /**
     * Redirect to a page (replace current page)
     */
    suspend fun redirectTo(url: String) {
        logger.debug("redirectTo: $url")
        if (navigationStack.isNotEmpty()) {
            navigationStack.removeAt(navigationStack.lastIndex)
        }
        navigationStack.add(url)
        redirectToImpl(url)
    }
    
    /**
     * Switch to tab bar page
     */
    suspend fun switchTab(url: String) {
        logger.debug("switchTab: $url")
        // Clear navigation stack when switching tabs
        navigationStack.clear()
        navigationStack.add(url)
        switchTabImpl(url)
    }
    
    /**
     * Relaunch to a page (clear all history)
     */
    suspend fun reLaunch(url: String) {
        logger.debug("reLaunch: $url")
        navigationStack.clear()
        navigationStack.add(url)
        reLaunchImpl(url)
    }
    
    /**
     * Get current page URL
     */
    fun getCurrentPage(): String? {
        return navigationStack.lastOrNull()
    }
    
    /**
     * Get navigation stack depth
     */
    fun getStackDepth(): Int = navigationStack.size
    
    private fun buildUrl(url: String, params: Map<String, String>?): String {
        if (params.isNullOrEmpty()) return url
        
        val queryString = params.entries.joinToString("&") { (k, v) ->
            "$k=$v"
        }
        return if (url.contains("?")) {
            "$url&$queryString"
        } else {
            "$url?$queryString"
        }
    }
    
    // Platform-specific implementations
    private suspend fun navigateToImpl(url: String) {
        // Override in platform-specific implementations
    }
    
    private suspend fun navigateBackImpl(delta: Int) {
        // Override in platform-specific implementations
    }
    
    private suspend fun redirectToImpl(url: String) {
        // Override in platform-specific implementations
    }
    
    private suspend fun switchTabImpl(url: String) {
        // Override in platform-specific implementations
    }
    
    private suspend fun reLaunchImpl(url: String) {
        // Override in platform-specific implementations
    }
}
