package com.microapp.runtime.view

import android.content.Context
import android.util.AttributeSet
import android.widget.Switch

/**
 * Switch 组件
 */
class MpSwitch @JvmOverloads constructor(
    context: Context,
    attrs: AttributeSet? = null,
    defStyleAttr: Int = 0
) : Switch(context, attrs, defStyleAttr) {

    private var changeHandler: String? = null

    init {
        layoutParams = LayoutParams(
            LayoutParams.WRAP_CONTENT,
            LayoutParams.WRAP_CONTENT
        )
    }

    /**
     * 设置开关状态
     */
    fun setSwitchChecked(checked: Boolean) {
        isChecked = checked
    }

    /**
     * 获取开关状态
     */
    fun getSwitchChecked(): Boolean = isChecked

    /**
     * 设置开关颜色
     */
    fun setSwitchColor(color: Int) {
        setTrackTintList(android.content.res.ColorStateList.valueOf(color))
    }

    /**
     * 设置已选中颜色
     */
    fun setCheckedColor(color: Int) {
        setThumbTintList(android.content.res.ColorStateList.valueOf(color))
    }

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
    fun setSwitchDisabled(disabled: Boolean) {
        isEnabled = !disabled
        alpha = if (disabled) 0.5f else 1.0f
    }
}