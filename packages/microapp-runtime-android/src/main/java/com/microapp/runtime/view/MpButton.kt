package com.microapp.runtime.view

import android.content.Context
import android.graphics.Color
import android.util.AttributeSet
import android.view.View
import com.google.android.material.button.MaterialButton

/**
 * Button 组件
 */
class MpButton @JvmOverloads constructor(
    context: Context,
    attrs: AttributeSet? = null,
    defStyleAttr: Int = 0
) : MaterialButton(context, attrs, defStyleAttr) {

    private var tapHandler: String? = null

    init {
        layoutParams = LayoutParams(
            LayoutParams.WRAP_CONTENT,
            LayoutParams.WRAP_CONTENT
        )
    }

    /**
     * 设置按钮文本
     */
    fun setButtonText(text: String) {
        this.text = text
    }

    /**
     * 设置按钮颜色
     */
    fun setButtonColor(color: Int) {
        setBackgroundColor(color)
    }

    /**
     * 设置文字颜色
     */
    fun setButtonTextColor(color: Int) {
        setTextColor(color)
    }

    /**
     * 设置圆角
     */
    fun setBorderRadius(radius: Float) {
        shapeAppearanceModel = shapeAppearanceModel.withCornerSize(radius)
    }

    /**
     * 绑定点击事件处理器
     */
    fun bindTapHandler(handler: String) {
        tapHandler = handler
        setOnClickListener {
            tapHandler?.let { handlerName ->
                // 触发 JS 事件处理
            }
        }
    }

    /**
     * 设置是否禁用
     */
    fun setDisabled(disabled: Boolean) {
        isEnabled = !disabled
        alpha = if (disabled) 0.5f else 1.0f
    }

    /**
     * 设置按钮类型
     */
    fun setButtonType(type: String) {
        when (type) {
            "primary" -> {
                setBackgroundColor(Color.parseColor("#1AAD19"))
                setTextColor(Color.WHITE)
            }
            "default" -> {
                setBackgroundColor(Color.WHITE)
                setTextColor(Color.BLACK)
            }
            "warn" -> {
                setBackgroundColor(Color.parseColor("#E64340"))
                setTextColor(Color.WHITE)
            }
        }
    }
}