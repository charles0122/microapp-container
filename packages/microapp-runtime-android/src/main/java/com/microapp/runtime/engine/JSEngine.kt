package com.microapp.runtime.engine

import android.content.Context

/**
 * JS 引擎接口
 */
interface JSEngine {
    /**
     * 初始化引擎
     */
    fun initialize()

    /**
     * 执行 JavaScript 代码
     */
    fun evaluate(script: String): Any?

    /**
     * 执行 JavaScript 文件
     */
    fun executeFile(filePath: String): Boolean

    /**
     * 调用 JS 方法
     */
    fun callMethod(methodName: String, vararg args: Any?): Any?

    /**
     * 设置全局对象
     */
    fun setGlobalObject(name: String, value: Any?)

    /**
     * 获取全局对象
     */
    fun getGlobalObject(name: String): Any?

    /**
     * 释放资源
     */
    fun dispose()
}

/**
 * JS 引擎工厂
 */
object JSEngineFactory {
    fun create(context: Context): JSEngine {
        // 默认使用 V8 引擎
        return V8Engine(context)
    }
}