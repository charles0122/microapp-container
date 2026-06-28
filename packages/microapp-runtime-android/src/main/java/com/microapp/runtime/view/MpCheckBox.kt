package com.microapp.runtime.view

import android.content.Context
import android.util.AttributeSet
import android.widget.CheckBox

/**
 * Checkbox 组件
 */
class MpCheckBox @JvmOverloads constructor(
    context: Context,
    attrs: AttributeSet? = null,
    defStyleAttr: Int = 0
) : CheckBox(context, attrs, defStyleAttr) {

    private var changeHandler: String? = null

    init {
        layoutParams = LayoutParams(
            LayoutParams.WRAP_CONTENT,
            LayoutParams.WRAP_CONTENT
        )
    }

    /**
     * 设置复选框标签
     */
    fun setLabel(label: String) {
        text = label
    }

    /**
     * 设置选中状态
     */
    fun setCheckedState(checked: Boolean) {
        isChecked = checked
    }

    /**
     * 获取选中状态
     */
    fun getCheckedState(): Boolean = isChecked

    /**
     * 绑定变化事件
     */
    fun bindChangeHandler(handler: String) {
        changeHandler = handler
        setOnCheckedChangeListener { _, isChecked ->
            changeHandler?.let {
                // 触发 JS 变化事件处理
            }
        }
    }

    /**
     * 设置是否禁用
     */
    fun setCheckboxDisabled(disabled: Boolean) {
        isEnabled = !disabled
        alpha = if (disabled) 0.5f else 1.0f
    }
}