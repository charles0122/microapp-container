package com.microapp.runtime.view

import android.content.Context
import android.util.AttributeSet
import android.view.ViewGroup
import android.widget.FrameLayout
import com.microapp.runtime.rendering.ComponentMapperManager
import com.microapp.runtime.rendering.VNode
import com.microapp.runtime.runtime.PageContext

/**
 * 基础 View 组件
 */
open class MpView @JvmOverloads constructor(
    context: Context,
    attrs: AttributeSet? = null,
    defStyleAttr: Int = 0
) : FrameLayout(context, attrs, defStyleAttr) {

    protected var pageContext: PageContext? = null
    protected var vnode: VNode? = null

    init {
        layoutParams = LayoutParams(
            LayoutParams.WRAP_CONTENT,
            LayoutParams.WRAP_CONTENT
        )
    }

    /**
     * 绑定页面上下文
     */
    fun bindPageContext(pageContext: PageContext) {
        this.pageContext = pageContext
    }

    /**
     * 绑定虚拟节点
     */
    fun bindVNode(vnode: VNode) {
        this.vnode = vnode
    }

    /**
     * 设置隐藏状态
     */
    fun setMpHidden(hidden: Boolean) {
        visibility = if (hidden) GONE else VISIBLE
    }

    /**
     * 设置 CSS 类名
     */
    fun setMpClass(className: String) {
        pageContext?.let {
            it.applyClassName(this, className)
        }
    }

    /**
     * 设置内联样式
     */
    fun setMpStyle(style: String) {
        pageContext?.let {
            it.applyStyle(this, style)
        }
    }

    /**
     * 添加子视图
     */
    fun addMpChild(child: MpView) {
        addView(child)
    }
}