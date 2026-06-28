package com.microapp.demo

import com.microapp.sdk.MicroAppConfig
import com.microapp.sdk.MicroAppSDK
import com.microapp.sdk.logger.Logger
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.launch

/**
 * Desktop Demo Application (JVM)
 */
class DesktopApp {
    
    private val scope = CoroutineScope(Dispatchers.Main + SupervisorJob())
    private val logger = Logger("DesktopApp")
    
    fun initialize() {
        logger.info("Initializing Desktop Demo App")
        logger.info("Platform: ${com.microapp.sdk.platform.Platform().name}")
        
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
    
    fun shutdown() {
        scope.launch {
            MicroAppSDK.clearCache()
            logger.info("Desktop App shutdown")
        }
    }
    
    companion object {
        @JvmStatic
        fun main(args: Array<String>) {
            val app = DesktopApp()
            app.initialize()
            
            // Simple console menu
            println("\n=== MicroApp Demo Console ===")
            println("1. Open Todo Applet")
            println("2. Open Store")
            println("3. Clear Cache")
            println("4. Exit")
            println("==============================")
            
            val scanner = java.util.Scanner(System.`in`)
            while (true) {
                print("Select option: ")
                when (scanner.nextLine()) {
                    "1" -> app.openTodoApplet()
                    "2" -> app.openStore()
                    "3" -> app.clearCache()
                    "4" -> {
                        app.shutdown()
                        break
                    }
                }
            }
        }
    }
}
