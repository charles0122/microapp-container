package com.microapp.demo

import android.app.Application
import android.content.Context
import com.microapp.sdk.MicroAppSDK
import com.microapp.sdk.MicroAppConfig
import com.microapp.sdk.storage.StorageManager

class DemoApplication : Application() {

    companion object {
        private const val APP_ID = "demo_app_id"
        private const val APP_SECRET = "demo_app_secret"
        private const val SERVER_URL = "https://api.microapp.com"
        
        private var instance: DemoApplication? = null
        
        fun getInstance(): DemoApplication {
            return instance ?: throw IllegalStateException("Application not initialized")
        }
    }

    override fun onCreate() {
        super.onCreate()
        instance = this
        
        initMicroAppSDK()
        initStorageManager()
    }

    private fun initMicroAppSDK() {
        val config = MicroAppConfig.Builder()
            .appId(APP_ID)
            .appSecret(APP_SECRET)
            .serverUrl(SERVER_URL)
            .debug(true)
            .build()
        
        MicroAppSDK.init(this, config)
    }

    private fun initStorageManager() {
        StorageManager.init(this)
    }

    fun getAppContext(): Context {
        return applicationContext
    }
}
