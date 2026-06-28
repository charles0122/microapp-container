package com.microapp.runtime.view

import android.content.Context
import android.util.AttributeSet
import android.view.View
import android.view.ViewGroup
import android.widget.LinearLayout
import android.widget.ScrollView

/**
 * ScrollView 组件
 */
class MpScrollView @JvmOverloads constructor(
    context: Context,
    attrs: AttributeSet? = null,
    defStyleAttr: Int = 0
) : ScrollView(context, attrs, defStyleAttr) {

    private val contentContainer: LinearLayout
    private var scrollHandler: String? = null
    private var scrollTop = 0
    private var scrollLeft = 0

    init {
        layoutParams = LayoutParams(
            LayoutParams.MATCH_PARENT,
            LayoutParams.WRAP_CONTENT
        )

        contentContainer = LinearLayout(context).apply {
            orientation = LinearLayout.VERTICAL
            layoutParams = LayoutParams(
                LayoutParams.MATCH_PARENT,
                LayoutParams.WRAP_CONTENT
            )
        }

        addView(contentContainer)
    }

    /**
     * 获取内容容器
     */
    fun getContentContainer(): LinearLayout = contentContainer

    /**
     * 添加子视图
     */
    fun addScrollChild(view: View) {
        contentContainer.addView(view)
    }

    /**
     * 移除子视图
     */
    fun removeScrollChild(view: View) {
        contentContainer.removeView(view)
    }

    /**
     * 清空子视图
     */
    fun clearScrollChildren() {
        contentContainer.removeAllViews()
    }

    /**
     * 设置滚动方向
     */
    fun setScrollDirection(direction: String) {
        contentContainer.orientation = when (direction) {
            "horizontal" -> LinearLayout.HORIZONTAL
            else -> LinearLayout.VERTICAL
        }
    }

    /**
     * 设置滚动条显示
     */
    fun setScrollbarVisible(visible: Boolean) {
        isVerticalScrollBarEnabled = visible
        isHorizontalScrollBarEnabled = visible
    }

    /**
     * 绑定滚动事件
     */
    fun bindScrollHandler(handler: String) {
        scrollHandler = handler
        setOnScrollChangeListener { _, _, scrollY, _, oldScrollY ->
            scrollTop = scrollY
            scrollLeft = scrollX
            scrollHandler?.let {
                // 触发 JS 滚动事件处理
            }
        }
    }

    /**
     * 滚动到指定位置
     */
    fun scrollToPosition(x: Int, y: Int, animated: Boolean = true) {
        if (animated) {
            smoothScrollTo(x, y)
        } else {
            scrollTo(x, y)
        }
    }

    /**
     * 获取当前滚动位置
     */
    fun getScrollPosition(): Pair<Int, Int> = Pair(scrollLeft, scrollTop)

    /**
     * 设置下拉刷新
     */
    fun setPullRefreshEnabled(enabled: Boolean) {
        // TODO: 实现下拉刷新功能
    }

    /**
     * 结束下拉刷新
     */
    fun finishPullRefresh() {
        // TODO: 结束下拉刷新状态
    }
}