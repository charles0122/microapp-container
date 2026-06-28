package com.microapp.runtime.view

import android.content.Context
import android.util.AttributeSet
import android.view.View
import android.view.ViewGroup
import androidx.recyclerview.widget.LinearLayoutManager
import androidx.recyclerview.widget.RecyclerView

/**
 * RecyclerView 列表组件
 */
class MpRecyclerView @JvmOverloads constructor(
    context: Context,
    attrs: AttributeSet? = null,
    defStyleAttr: Int = 0
) : RecyclerView(context, attrs, defStyleAttr) {

    private var itemClickHandler: String? = null
    private var scrollHandler: String? = null
    private var adapter: MpListAdapter? = null

    init {
        layoutParams = LayoutParams(
            LayoutParams.MATCH_PARENT,
            LayoutParams.WRAP_CONTENT
        )

        layoutManager = LinearLayoutManager(context)
    }

    /**
     * 设置列表数据
     */
    fun setItems(items: List<Map<String, Any?>>) {
        if (adapter == null) {
            adapter = MpListAdapter(items.toMutableList()) { position ->
                itemClickHandler?.let {
                    // 触发 JS 点击事件处理
                }
            }
            setAdapter(adapter)
        } else {
            adapter?.updateItems(items)
        }
    }

    /**
     * 更新列表数据
     */
    fun updateItems(items: List<Map<String, Any?>>) {
        adapter?.updateItems(items)
    }

    /**
     * 添加列表项
     */
    fun addItem(item: Map<String, Any?>) {
        adapter?.addItem(item)
    }

    /**
     * 移除列表项
     */
    fun removeItem(position: Int) {
        adapter?.removeItem(position)
    }

    /**
     * 设置列表项点击事件
     */
    fun bindItemClickHandler(handler: String) {
        itemClickHandler = handler
    }

    /**
     * 设置滚动事件
     */
    fun bindScrollHandler(handler: String) {
        scrollHandler = handler
        addOnScrollListener(object : OnScrollListener() {
            override fun onScrolled(recyclerView: RecyclerView, dx: Int, dy: Int) {
                scrollHandler?.let {
                    // 触发 JS 滚动事件处理
                }
            }
        })
    }

    /**
     * 设置布局方向
     */
    fun setLayoutDirection(direction: String) {
        layoutManager = when (direction) {
            "horizontal" -> LinearLayoutManager(context, LinearLayoutManager.HORIZONTAL, false)
            else -> LinearLayoutManager(context)
        }
    }

    /**
     * 设置分隔线
     */
    fun setDivider(divider: Map<String, Any?>) {
        // TODO: 实现分隔线
    }

    /**
     * 滚动到指定位置
     */
    fun scrollToPosition(position: Int, animated: Boolean = true) {
        if (animated) {
            smoothScrollToPosition(position)
        } else {
            scrollToPosition(position)
        }
    }
}

/**
 * 列表适配器
 */
class MpListAdapter(
    private val items: MutableList<Map<String, Any?>>,
    private val onItemClick: (Int) -> Unit
) : RecyclerView.Adapter<MpListAdapter.ViewHolder>() {

    class ViewHolder(view: View) : RecyclerView.ViewHolder(view)

    override fun onCreateViewHolder(parent: ViewGroup, viewType: Int): ViewHolder {
        val view = View(parent.context).apply {
            layoutParams = ViewGroup.LayoutParams(
                ViewGroup.LayoutParams.MATCH_PARENT,
                ViewGroup.LayoutParams.WRAP_CONTENT
            )
        }
        return ViewHolder(view)
    }

    override fun onBindViewHolder(holder: ViewHolder, position: Int) {
        holder.itemView.setOnClickListener {
            onItemClick(position)
        }
    }

    override fun getItemCount(): Int = items.size

    fun updateItems(newItems: List<Map<String, Any?>>) {
        items.clear()
        items.addAll(newItems)
        notifyDataSetChanged()
    }

    fun addItem(item: Map<String, Any?>) {
        items.add(item)
        notifyItemInserted(items.size - 1)
    }

    fun removeItem(position: Int) {
        if (position in items.indices) {
            items.removeAt(position)
            notifyItemRemoved(position)
        }
    }
}