package com.microapp.runtime.view

import android.content.Context
import android.graphics.Color
import android.util.AttributeSet
import android.util.TypedValue
import android.view.Gravity
import android.widget.TextView

/**
 * Text 组件
 */
class MpTextView @JvmOverloads constructor(
    context: Context,
    attrs: AttributeSet? = null,
    defStyleAttr: Int = 0
) : TextView(context, attrs, defStyleAttr) {

    init {
        layoutParams = LayoutParams(
            LayoutParams.WRAP_CONTENT,
            LayoutParams.WRAP_CONTENT
        )
    }

    /**
     * 设置文本内容
     */
    fun setTextContent(text: String) {
        this.text = text
    }

    /**
     * 设置文字颜色
     */
    fun setTextColorValue(color: Int) {
        setTextColor(color)
    }

    /**
     * 设置文字颜色（十六进制字符串）
     */
    fun setTextColorHex(colorHex: String) {
        try {
            setTextColor(Color.parseColor(colorHex))
        } catch (e: Exception) {
            setTextColor(Color.BLACK)
        }
    }

    /**
     * 设置字体大小
     */
    fun setFontSize(size: Number) {
        setTextSize(TypedValue.COMPLEX_UNIT_SP, size.toFloat())
    }

    /**
     * 设置文字对齐
     */
    fun setTextAlign(align: String) {
        gravity = when (align) {
            "center" -> Gravity.CENTER_HORIZONTAL
            "right" -> Gravity.END
            else -> Gravity.START
        }
    }

    /**
     * 设置行高
     */
    fun setLineHeight(lineHeight: Int) {
        setLineSpacing(lineHeight.toFloat() - textSize, 0f)
    }

    /**
     * 设置文字装饰线
     */
    fun setTextDecoration(line: String) {
        paintFlags = when (line) {
            "underline" -> paintFlags or android.graphics.Paint.UNDERLINE_TEXT_FLAG
            "line-through" -> paintFlags or android.graphics.Paint.STRIKE_THRU_TEXT_FLAG
            else -> paintFlags
        }
    }
}