package com.microapp.sdk.bridge

import com.microapp.sdk.api.*
import com.microapp.sdk.logger.Logger

/**
 * API Bridge - Main entry point for all API communications
 */
class APIBridge(private val appletId: String) {
    
    private val logger = Logger("APIBridge[$appletId]")
    
    val storage: StorageBridge = StorageBridge(appletId)
    val ui: UIBridge = UIBridge(appletId)
    val navigation: NavigationBridge = NavigationBridge(appletId)
    val system: SystemBridge = SystemBridge(appletId)
    
    fun initialize() {
        logger.info("APIBridge initialized for applet: $appletId")
    }
    
    fun release() {
        logger.info("APIBridge released for applet: $appletId")
    }
    
    companion object {
        private val bridges = mutableMapOf<String, APIBridge>()
        
        fun getBridge(appletId: String): APIBridge {
            return bridges.getOrPut(appletId) { APIBridge(appletId) }
        }
        
        fun releaseBridge(appletId: String) {
            bridges[appletId]?.release()
            bridges.remove(appletId)
        }
    }
}
