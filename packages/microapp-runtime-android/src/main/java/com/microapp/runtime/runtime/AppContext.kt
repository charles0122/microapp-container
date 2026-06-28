package com.microapp.runtime.runtime

import android.content.Context
import android.content.Intent
import com.microapp.runtime.engine.JSEngine
import com.microapp.runtime.engine.V8Engine

/**
 * App 上下文
 */
class AppContext(private val context: Context) {
    var globalData: MutableMap<String, Any?> = mutableMapOf()
    val pages: MutableMap<String, PageContext> = mutableMapOf()
    var currentPage: PageContext? = null

    private var jsEngine: JSEngine? = null

    /**
     * 初始化 JS 引擎
     */
    fun initJSEngine(): JSEngine {
        if (jsEngine == null) {
            jsEngine = V8Engine(context)
        }
        return jsEngine!!
    }

    /**
     * 获取 JS 引擎
     */
    fun getJSEngine(): JSEngine? = jsEngine

    /**
     * 注册小程序
     */
    fun registerMiniApp(appInfo: Map<String, Any?>) {
        // TODO: 注册小程序信息
    }

    /**
     * 创建页面上下文
     */
    fun createPageContext(pagePath: String): PageContext {
        return PageContext(pagePath, this).also {
            pages[pagePath] = it
        }
    }

    /**
     * 设置当前页面
     */
    fun setCurrentPage(pageContext: PageContext) {
        currentPage = pageContext
    }

    /**
     * 导航到指定页面
     */
    fun navigateTo(url: String) {
        val intent = Intent(context, com.microapp.runtime.MicroAppActivity::class.java).apply {
            putExtra("page_path", url)
        }
        context.startActivity(intent)
    }

    /**
     * 获取 Android Context
     */
    fun getAndroidContext(): Context = context
}