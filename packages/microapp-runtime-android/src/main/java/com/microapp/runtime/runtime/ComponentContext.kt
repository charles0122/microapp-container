package com.microapp.runtime.runtime

import android.view.View
import com.microapp.runtime.rendering.VNode

/**
 * 组件上下文
 */
class ComponentContext(
    private val pageContext: PageContext,
    private val node: VNode
) {
    private val children = mutableListOf<ComponentContext>()

    /**
     * 获取组件数据
     */
    fun getData(): MutableMap<String, Any?> = pageContext.data

    /**
     * 设置组件数据
     */
    fun setData(key: String, value: Any?) {
        pageContext.data[key] = value
    }

    /**
     * 获取组件属性
     */
    fun getAttributes(): MutableMap<String, Any?> = node.attrs

    /**
     * 设置组件属性
     */
    fun setAttribute(key: String, value: Any?) {
        node.attrs[key] = value
    }

    /**
     * 获取组件样式
     */
    fun getStyle(key: String): Any? {
        return (node.attrs["style"] as? Map<String, Any?>)?.get(key)
    }

    /**
     * 设置组件样式
     */
    fun setStyle(key: String, value: Any?) {
        val style = node.attrs["style"] as? MutableMap<String, Any?> ?: mutableMapOf()
        style[key] = value
        node.attrs["style"] = style
    }

    /**
     * 获取组件子节点
     */
    fun getChildren(): List<ComponentContext> = children

    /**
     * 添加子组件上下文
     */
    fun addChild(child: ComponentContext) {
        children.add(child)
    }

    /**
     * 获取页面上下文
     */
    fun getPageContext(): PageContext = pageContext

    /**
     * 调用页面方法
     */
    fun callMethod(name: String, args: Map<String, Any?> = emptyMap()) {
        pageContext.callMethod(name, args)
    }

    /**
     * 评估表达式
     */
    fun evaluateExpression(expression: String): Any? {
        return pageContext.evaluateExpression(expression)
    }
}