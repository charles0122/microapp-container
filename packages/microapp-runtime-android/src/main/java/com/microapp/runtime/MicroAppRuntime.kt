package com.microapp.runtime

import android.app.Application
import android.content.Context
import com.microapp.runtime.api.*
import com.microapp.runtime.engine.JSEngine
import com.microapp.runtime.engine.JSEngineFactory
import com.microapp.runtime.runtime.AppContext

/**
 * MicroApp 运行时入口
 */
class MicroAppRuntime private constructor(private val context: Context) {

    private var appContext: AppContext? = null
    private var jsEngine: JSEngine? = null

    private val storageAPI: StorageAPI by lazy { StorageAPI(context) }
    private val uiAPI: UIAPI by lazy { UIAPI(context) }
    private val navigationAPI: NavigationAPI by lazy { NavigationAPI(context) }
    private val networkAPI: NetworkAPI by lazy { NetworkAPI(context) }
    private val systemAPI: SystemAPI by lazy { SystemAPI(context) }

    /**
     * 初始化运行时
     */
    fun initialize(): MicroAppRuntime {
        // 初始化 App 上下文
        appContext = AppContext(context)

        // 初始化 JS 引擎
        jsEngine = JSEngineFactory.create(context)
        jsEngine?.initialize()

        // 注册全局 API
        registerGlobalAPIs()

        return this
    }

    /**
     * 注册全局 API
     */
    private fun registerGlobalAPIs() {
        jsEngine?.let { engine ->
            engine.setGlobalObject("storage", storageAPI)
            engine.setGlobalObject("ui", uiAPI)
            engine.setGlobalObject("navigation", navigationAPI)
            engine.setGlobalObject("network", networkAPI)
            engine.setGlobalObject("system", systemAPI)
        }
    }

    /**
     * 加载小程序
     */
    fun loadMiniApp(appId: String, appInfo: Map<String, Any?>): Boolean {
        // TODO: 实现小程序加载逻辑
        return true
    }

    /**
     * 执行小程序代码
     */
    fun executeScript(script: String): Any? {
        return jsEngine?.evaluate(script)
    }

    /**
     * 获取 App 上下文
     */
    fun getAppContext(): AppContext? = appContext

    /**
     * 获取 JS 引擎
     */
    fun getJSEngine(): JSEngine? = jsEngine

    /**
     * 获取存储 API
     */
    fun getStorageAPI(): StorageAPI = storageAPI

    /**
     * 获取 UI API
     */
    fun getUIAPI(): UIAPI = uiAPI

    /**
     * 获取导航 API
     */
    fun getNavigationAPI(): NavigationAPI = navigationAPI

    /**
     * 获取网络 API
     */
    fun getNetworkAPI(): NetworkAPI = networkAPI

    /**
     * 获取系统 API
     */
    fun getSystemAPI(): SystemAPI = systemAPI

    /**
     * 销毁运行时
     */
    fun destroy() {
        jsEngine?.dispose()
        jsEngine = null
        appContext = null
    }

    companion object {
        private var instance: MicroAppRuntime? = null

        /**
         * 获取运行时实例
         */
        fun getInstance(context: Context): MicroAppRuntime {
            if (instance == null) {
                instance = MicroAppRuntime(context.applicationContext)
            }
            return instance!!
        }

        /**
         * 初始化运行时
         */
        fun initialize(context: Context): MicroAppRuntime {
            return getInstance(context).initialize()
        }

        /**
         * 销毁运行时
         */
        fun destroy() {
            instance?.destroy()
            instance = null
        }
    }
}

/**
 * Application 类
 */
class MicroAppApplication : Application() {

    override fun onCreate() {
        super.onCreate()
        MicroAppRuntime.initialize(this)
    }

    override fun onTerminate() {
        super.onTerminate()
        MicroAppRuntime.destroy()
    }
}