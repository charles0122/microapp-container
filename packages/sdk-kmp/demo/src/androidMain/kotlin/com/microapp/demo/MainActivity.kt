package com.microapp.demo

import android.os.Bundle
import androidx.appcompat.app.AppCompatActivity
import com.microapp.sdk.MicroAppConfig
import com.microapp.sdk.MicroAppSDK
import com.microapp.sdk.logger.Logger
import com.microapp.sdk.storage.StorageManager
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.launch

/**
 * Android Demo Application
 */
class MainActivity : AppCompatActivity() {
    
    private val scope = CoroutineScope(Dispatchers.Main + SupervisorJob())
    private val logger = Logger("MainActivity")
    
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        
        // Initialize storage with application context
        StorageManager.initializeAndroidStorage(applicationContext)
        
        setupUI()
        initSDK()
    }
    
    private fun setupUI() {
        setContentView(R.layout.activity_main)
        
        findViewById<android.widget.Button>(R.id.btn_open_todo).setOnClickListener {
            openTodoApplet()
        }
        
        findViewById<android.widget.Button>(R.id.btn_open_store).setOnClickListener {
            openStore()
        }
        
        findViewById<android.widget.Button>(R.id.btn_clear_cache).setOnClickListener {
            clearCache()
        }
    }
    
    private fun initSDK() {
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
    
    private fun openTodoApplet() {
        scope.launch {
            val applet = MicroAppSDK.launchApplet("todo_app")
            logger.info("Opened applet: ${applet.name}")
            
            // Store some data for the applet
            val storage = StorageManager("todo_app")
            storage.setString("last_opened", System.currentTimeMillis().toString())
        }
    }
    
    private fun openStore() {
        scope.launch {
            val applet = MicroAppSDK.launchApplet("store_app")
            logger.info("Opened applet: ${applet.name}")
        }
    }
    
    private fun clearCache() {
        scope.launch {
            MicroAppSDK.clearCache()
            logger.info("Cache cleared")
        }
    }
    
    override fun onDestroy() {
        super.onDestroy()
        scope.cancel()
    }
}
