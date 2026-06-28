package com.microapp.runtime.view

import android.content.Context
import android.graphics.Color
import android.text.Editable
import android.text.InputType
import android.text.TextWatcher
import android.util.AttributeSet
import android.view.Gravity
import android.widget.EditText

/**
 * Input 组件
 */
class MpEditText @JvmOverloads constructor(
    context: Context,
    attrs: AttributeSet? = null,
    defStyleAttr: Int = 0
) : EditText(context, attrs, defStyleAttr) {

    private var inputHandler: String? = null
    private var changeHandler: String? = null
    private var focusHandler: String? = null
    private var blurHandler: String? = null

    init {
        layoutParams = LayoutParams(
            LayoutParams.MATCH_PARENT,
            LayoutParams.WRAP_CONTENT
        )
        gravity = Gravity.START or Gravity.CENTER_VERTICAL
    }

    /**
     * 设置占位符
     */
    fun setPlaceholder(placeholder: String) {
        hint = placeholder
    }

    /**
     * 设置占位符颜色
     */
    fun setPlaceholderColor(color: Int) {
        setHintTextColor(color)
    }

    /**
     * 设置输入类型
     */
    fun setInputType(type: String) {
        inputType = when (type) {
            "text" -> InputType.TYPE_CLASS_TEXT
            "number" -> InputType.TYPE_CLASS_NUMBER
            "digit" -> InputType.TYPE_NUMBER_FLAG_DECIMAL
            "phone" -> InputType.TYPE_CLASS_PHONE
            "password" -> InputType.TYPE_TEXT_VARIATION_PASSWORD
            "email" -> InputType.TYPE_TEXT_VARIATION_EMAIL_ADDRESS
            "textarea" -> InputType.TYPE_TEXT_FLAG_MULTI_LINE
            else -> InputType.TYPE_CLASS_TEXT
        }
    }

    /**
     * 绑定输入事件
     */
    fun bindInputHandler(handler: String) {
        inputHandler = handler
        addTextChangedListener(object : TextWatcher {
            override fun beforeTextChanged(s: CharSequence?, start: Int, count: Int, after: Int) {}
            override fun onTextChanged(s: CharSequence?, start: Int, before: Int, count: Int) {}
            override fun afterTextChanged(s: Editable?) {
                inputHandler?.let {
                    // 触发 JS 输入事件处理
                }
            }
        })
    }

    /**
     * 绑定变化事件
     */
    fun bindChangeHandler(handler: String) {
        changeHandler = handler
        addTextChangedListener(object : TextWatcher {
            override fun beforeTextChanged(s: CharSequence?, start: Int, count: Int, after: Int) {}
            override fun onTextChanged(s: CharSequence?, start: Int, before: Int, count: Int) {}
            override fun afterTextChanged(s: Editable?) {
                changeHandler?.let {
                    // 触发 JS 变化事件处理
                }
            }
        })
    }

    /**
     * 绑定焦点事件
     */
    fun bindFocusHandler(handler: String) {
        focusHandler = handler
        setOnFocusChangeListener { _, hasFocus ->
            if (hasFocus) {
                focusHandler?.let {
                    // 触发 JS 焦点事件处理
                }
            }
        }
    }

    /**
     * 绑定失焦事件
     */
    fun bindBlurHandler(handler: String) {
        blurHandler = handler
        setOnFocusChangeListener { _, hasFocus ->
            if (!hasFocus) {
                blurHandler?.let {
                    // 触发 JS 失焦事件处理
                }
            }
        }
    }

    /**
     * 设置是否禁用
     */
    fun setInputDisabled(disabled: Boolean) {
        isEnabled = !disabled
        alpha = if (disabled) 0.5f else 1.0f
    }

    /**
     * 设置最大长度
     */
    fun setMaxLength(maxLength: Int) {
        filters = arrayOf(android.text.InputFilter.LengthFilter(maxLength))
    }

    /**
     * 获取输入值
     */
    fun getInputValue(): String = text.toString()

    /**
     * 设置输入值
     */
    fun setInputValue(value: String) {
        setText(value)
    }
}