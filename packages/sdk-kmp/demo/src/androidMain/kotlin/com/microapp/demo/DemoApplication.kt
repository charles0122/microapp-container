package com.microapp.demo

import android.app.Application

/**
 * Android Demo Application class
 */
class DemoApplication : Application() {
    
    override fun onCreate() {
        super.onCreate()
        
        // Initialize SDK components
        com.microapp.sdk.logger.AndroidLogger.init()
    }
}
