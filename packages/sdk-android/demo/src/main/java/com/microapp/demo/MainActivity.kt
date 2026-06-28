package com.microapp.demo

import android.os.Bundle
import android.widget.Button
import android.widget.Toast
import androidx.appcompat.app.AppCompatActivity
import com.microapp.MicroAppletContainerActivity
import com.microapp.sdk.MicroAppSDK
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.cancel
import kotlinx.coroutines.launch

class MainActivity : AppCompatActivity() {

    private val scope = CoroutineScope(SupervisorJob() + Dispatchers.Main)

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        setContentView(R.layout.activity_main)

        initViews()
        initSDK()
    }

    private fun initViews() {
        val launchTodoButton = findViewById<Button>(R.id.launch_todo_button)
        val launchDemoButton = findViewById<Button>(R.id.launch_demo_button)
        val openStoreButton = findViewById<Button>(R.id.open_store_button)
        val clearCacheButton = findViewById<Button>(R.id.clear_cache_button)
        val preloadButton = findViewById<Button>(R.id.preload_button)

        launchTodoButton.setOnClickListener {
            launchApplet("todo")
        }

        launchDemoButton.setOnClickListener {
            launchApplet("demo")
        }

        openStoreButton.setOnClickListener {
            com.microapp.AppletStoreActivity::class.java.let { clazz ->
                startActivity(android.content.Intent(this, clazz))
            }
        }

        clearCacheButton.setOnClickListener {
            clearCache()
        }

        preloadButton.setOnClickListener {
            preloadApplet()
        }
    }

    private fun initSDK() {
        scope.launch {
            try {
                MicroAppSDK.init(
                    appId = "demo_app_id",
                    appSecret = "demo_app_secret",
                    serverUrl = "https://api.microapp.com",
                    debug = true
                )
                Toast.makeText(this@MainActivity, "SDK初始化成功", Toast.LENGTH_SHORT).show()
            } catch (e: Exception) {
                Toast.makeText(this@MainActivity, "SDK初始化失败: ${e.message}", Toast.LENGTH_LONG).show()
            }
        }
    }

    private fun launchApplet(appletId: String) {
        val intent = MicroAppletContainerActivity.createIntent(this, appletId)
        startActivity(intent)
    }

    private fun clearCache() {
        scope.launch {
            try {
                MicroAppSDK.clearCache()
                Toast.makeText(this@MainActivity, "缓存已清除", Toast.LENGTH_SHORT).show()
            } catch (e: Exception) {
                Toast.makeText(this@MainActivity, "清除缓存失败: ${e.message}", Toast.LENGTH_SHORT).show()
            }
        }
    }

    private fun preloadApplet() {
        scope.launch {
            try {
                MicroAppSDK.preloadApplet("todo")
                Toast.makeText(this@MainActivity, "预加载完成", Toast.LENGTH_SHORT).show()
            } catch (e: Exception) {
                Toast.makeText(this@MainActivity, "预加载失败: ${e.message}", Toast.LENGTH_SHORT).show()
            }
        }
    }

    override fun onDestroy() {
        super.onDestroy()
        scope.cancel()
    }
}
