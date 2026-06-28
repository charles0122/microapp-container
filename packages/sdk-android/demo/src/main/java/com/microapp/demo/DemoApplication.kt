package com.microapp.demo

import android.app.Application
import com.microapp.sdk.MicroAppSDK
import com.microapp.sdk.manager.StorageManager
import com.microapp.sdk.util.Logger
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.launch

class DemoApplication : Application() {

    private val scope = CoroutineScope(SupervisorJob() + Dispatchers.Main)

    override fun onCreate() {
        super.onCreate()

        StorageManager.setContext(this)

        scope.launch {
            try {
                MicroAppSDK.init(
                    appId = "demo_app_id",
                    appSecret = "demo_app_secret",
                    serverUrl = "https://api.microapp.com",
                    debug = true
                )
                Logger.i("DemoApplication", "MicroAppSDK initialized")
            } catch (e: Exception) {
                Logger.e("DemoApplication", "Failed to initialize MicroAppSDK", e)
            }
        }
    }
}
