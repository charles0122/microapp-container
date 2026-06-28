package com.microapp.runtime.runtime

import android.content.Context
import android.view.View
import android.view.ViewGroup
import com.microapp.runtime.rendering.*

/**
 * 页面上下文
 */
class PageContext(
    val pagePath: String,
    private val appContext: AppContext
) {
    var data: MutableMap<String, Any?> = mutableMapOf()
    var pageStyles: Map<String, Map<String, Any?>> = emptyMap()

    private val wxml: String = ""
    private val wxss: String = ""

    private val dataBinding = DataBinding(this)
    private val eventDispatcher = EventDispatcher(this)
    private val styleCalculator: StyleCalculator = StyleCalculator(pageStyles)

    /**
     * 设置数据
     */
    fun setData(newData: Map<String, Any?>) {
        data.putAll(newData)
        // 触发 UI 更新
    }

    /**
     * 调用方法
     */
    fun callMethod(name: String, args: Map<String, Any?> = emptyMap()) {
        // TODO: 从 JS 运行时获取方法并调用
    }

    /**
     * 评估表达式
     */
    fun evaluateExpression(expression: String): Any? {
        return dataBinding.evaluate(expression)
    }

    /**
     * 应用类名样式
     */
    fun applyClassName(view: View, className: String) {
        val classes = className.split(" ")
        val styles = styleCalculator.computeStyle(classes, null)
        applyStylesToView(view, styles)
    }

    /**
     * 应用样式
     */
    fun applyStyle(view: View, styleString: String) {
        val styles = StyleParser().parseStyleDeclaration(styleString)
        applyStylesToView(view, styles)
    }

    /**
     * 导航到指定页面
     */
    fun navigateTo(url: String) {
        appContext.navigateTo(url)
    }

    /**
     * 获取 App 上下文
     */
    fun getAppContext(): AppContext = appContext

    private fun applyStylesToView(view: View, styles: Map<String, Any?>) {
        // 应用布局参数
        if (view.layoutParams == null) {
            view.layoutParams = ViewGroup.LayoutParams(
                ViewGroup.LayoutParams.WRAP_CONTENT,
                ViewGroup.LayoutParams.WRAP_CONTENT
            )
        }

        // 宽度
        (styles["width"] as? Number)?.let {
            view.layoutParams.width = it.toInt()
        }

        // 高度
        (styles["height"] as? Number)?.let {
            view.layoutParams.height = it.toInt()
        }

        // 背景色
        (styles["background-color"] as? Int)?.let {
            view.setBackgroundColor(it)
        }

        // 圆角
        (styles["border-radius"] as? Number)?.let {
            view.background = android.graphics.drawable.GradientDrawable().apply {
                cornerRadius = it.toFloat()
            }
        }

        // Flex 布局
        if (styles["display"] == "flex") {
            setupFlexLayout(view, styles)
        }
    }

    private fun setupFlexLayout(view: View, styles: Map<String, Any?>) {
        if (view !is android.widget.LinearLayout) return

        view.orientation = if ((styles["flex-direction"] as? Int) == 1) {
            android.widget.LinearLayout.VERTICAL
        } else {
            android.widget.LinearLayout.HORIZONTAL
        }

        (styles["justify-content"] as? Int)?.let {
            view.gravity = it
        }

        (styles["align-items"] as? Int)?.let {
            view.gravity = view.gravity or it
        }
    }
}