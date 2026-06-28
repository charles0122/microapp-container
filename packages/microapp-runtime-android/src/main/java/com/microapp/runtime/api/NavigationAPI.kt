package com.microapp.runtime.api

import android.app.Activity
import android.content.Context
import android.content.Intent
import android.os.Handler
import android.os.Looper

/**
 * 导航 API
 */
class NavigationAPI(private val context: Context) {

    private val handler = Handler(Looper.getMainLooper())

    /**
     * 导航到指定页面
     */
    fun navigateTo(url: String, animated: Boolean = true) {
        handler.post {
            val intent = Intent(context, getTargetActivity(url)).apply {
                putExtra("page_path", url)
                putExtra("animated", animated)
            }
            context.startActivity(intent)

            if (context is Activity) {
                if (animated) {
                    context.overridePendingTransition(
                        android.R.anim.slide_in_left,
                        android.R.anim.slide_out_right
                    )
                }
            }
        }
    }

    /**
     * 导航返回
     */
    fun navigateBack(delta: Int = 1, animated: Boolean = true) {
        handler.post {
            if (context is Activity) {
                if (animated) {
                    context.overridePendingTransition(
                        android.R.anim.slide_in_left,
                        android.R.anim.slide_out_right
                    )
                }
                context.finish()
            }
        }
    }

    /**
     * 切换到 Tab 页面
     */
    fun switchTab(url: String) {
        handler.post {
            // TODO: 实现 tab 切换逻辑
            val intent = Intent(context, getTargetActivity(url)).apply {
                putExtra("page_path", url)
                putExtra("switch_tab", true)
            }
            context.startActivity(intent)
        }
    }

    /**
     * 重定向到页面
     */
    fun redirectTo(url: String) {
        handler.post {
            val intent = Intent(context, getTargetActivity(url)).apply {
                putExtra("page_path", url)
                putExtra("redirect", true)
                flags = Intent.FLAG_ACTIVITY_CLEAR_TOP
            }
            context.startActivity(intent)
        }
    }

    /**
     * 获取目标 Activity
     */
    private fun getTargetActivity(url: String): Class<*> {
        // TODO: 根据 url 解析并返回目标 Activity
        return com.microapp.runtime.MicroAppActivity::class.java
    }

    /**
     * 获取当前页面路径
     */
    fun getCurrentPage(): String? {
        // TODO: 返回当前页面路径
        return null
    }
}

/**
 * 页面路由管理器
 */
object PageRouter {
    private val pageRegistry = mutableMapOf<String, Class<*>>()

    /**
     * 注册页面
     */
    fun registerPage(path: String, activityClass: Class<*>) {
        pageRegistry[path] = activityClass
    }

    /**
     * 获取已注册页面
     */
    fun getPage(path: String): Class<*>? {
        return pageRegistry[path]
    }

    /**
     * 检查页面是否已注册
     */
    fun isPageRegistered(path: String): Boolean {
        return pageRegistry.containsKey(path)
    }
}