package com.microapp.runtime.view

import android.content.Context
import android.widget.FrameLayout
import com.microapp.runtime.rendering.*
import com.microapp.runtime.runtime.PageContext

/**
 * 小程序页面渲染器
 */
class MpPageRenderer @JvmOverloads constructor(
    context: Context,
    private val pageContext: PageContext,
    private val wxml: String,
    private val wxss: String
) : FrameLayout(context) {

    private val wxmlParser = WxmlParser()
    private val styleParser = StyleParser()

    init {
        render()
    }

    /**
     * 重新渲染页面
     */
    fun reRender() {
        removeAllViews()
        render()
    }

    private fun render() {
        // 解析 WXML
        val ast = wxmlParser.parse(wxml)

        // 解析 WXSS
        pageContext.pageStyles = styleParser.parse(wxss)

        // 构建虚拟 DOM
        val vdom = buildVirtualDOM(ast)

        // 渲染为 Android View
        addView(renderVNode(vdom))
    }

    private fun buildVirtualDOM(node: WxmlNode): VNode {
        return when (node) {
            is WxmlText -> VNode.text(node.content)

            is WxmlInterpolation -> {
                val value = pageContext.evaluateExpression(node.expression)
                VNode.text(value?.toString() ?: "")
            }

            is WxmlElement -> {
                val vnode = VNode.element(node.tagName) {
                    // 处理 wx:if
                    val wxIf = node.attributes["wx:if"]
                    if (wxIf != null && pageContext.evaluateExpression(wxIf) != true) {
                        return@element
                    }

                    // 处理 wx:for
                    val wxFor = node.attributes["wx:for"]
                    if (wxFor != null) {
                        val items = pageContext.evaluateExpression(wxFor) as? List<*> ?: emptyList<Any>()
                        val itemName = node.attributes["wx-for-item"] ?: "item"
                        val indexName = node.attributes["wx-for-index"] ?: "index"

                        items.forEachIndexed { index, item ->
                            pageContext.data[itemName] = item
                            pageContext.data[indexName] = index

                            for (child in node.children) {
                                children.add(buildVirtualDOM(child))
                            }
                        }
                    } else {
                        // 递归处理子节点
                        for (child in node.children) {
                            children.add(buildVirtualDOM(child))
                        }
                    }
                }

                // 复制属性
                vnode.attrs.putAll(node.attributes)

                // 处理插值表达式属性
                for ((key, value) in vnode.attrs) {
                    if (value is String && value.contains("{{")) {
                        vnode.attrs[key] = pageContext.evaluateExpression(value)
                    }
                }

                vnode
            }
        }
    }

    private fun renderVNode(node: VNode): View {
        val mapper = ComponentMapperManager.get(node.tag)

        if (mapper != null) {
            return mapper.mapToView(node, pageContext, this)
        }

        // 默认容器
        return android.widget.LinearLayout(context).apply {
            orientation = android.widget.LinearLayout.VERTICAL

            for (child in node.children) {
                addView(renderVNode(child))
            }
        }
    }

    /**
     * 更新页面数据
     */
    fun updateData(newData: Map<String, Any?>) {
        pageContext.setData(newData)
        reRender()
    }

    /**
     * 获取页面根视图
     */
    fun getPageRootView(): View = this
}