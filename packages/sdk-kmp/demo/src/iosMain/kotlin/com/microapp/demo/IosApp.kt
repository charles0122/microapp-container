package com.microapp.demo

import com.microapp.sdk.MicroAppConfig
import com.microapp.sdk.MicroAppSDK
import com.microapp.sdk.logger.Logger
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.launch

/**
 * iOS Demo Application
 */
class IosApp {
    
    private val scope = CoroutineScope(Dispatchers.Main + SupervisorJob())
    private val logger = Logger("IosApp")
    
    fun initialize() {
        logger.info("Initializing iOS Demo App")
        
        scope.launch {
            MicroAppSDK.init(
                MicroAppConfig(
                    appId = "demo_app_id",
                    appSecret = "demo_app_secret",
                    serverUrl = "https://demo.microapp.com",
                    debug = true
                )
            )
            logger.info("SDK initialized successfully")
        }
    }
    
    fun openTodoApplet() {
        scope.launch {
            val applet = MicroAppSDK.launchApplet("todo_app")
            logger.info("Opened applet: ${applet.name}")
        }
    }
    
    fun openStore() {
        scope.launch {
            val applet = MicroAppSDK.launchApplet("store_app")
            logger.info("Opened applet: ${applet.name}")
        }
    }
    
    fun clearCache() {
        scope.launch {
            MicroAppSDK.clearCache()
            logger.info("Cache cleared")
        }
    }
}
