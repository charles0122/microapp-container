package com.microapp.runtime.rendering

import android.content.Context
import android.graphics.Color
import android.util.TypedValue
import android.view.View
import android.view.ViewGroup
import android.widget.LinearLayout

/**
 * WXSS 样式解析器
 */
class StyleParser(private val screenWidth: Int = 750) {

    /**
     * 解析 WXSS 样式字符串
     */
    fun parse(wxss: String): Map<String, Map<String, Any?>> {
        val styles = mutableMapOf<String, Map<String, Any?>>()

        // 匹配选择器和样式块
        val pattern = Regex("""([^{}]+)\{([^{}]*)\}""")

        pattern.findAll(wxss).forEach { match ->
            val selector = match.groupValues[1].trim()
            val styleString = match.groupValues[2]
            styles[selector] = parseStyleDeclaration(styleString)
        }

        return styles
    }

    /**
     * 解析样式声明
     */
    fun parseStyleDeclaration(styleString: String): Map<String, Any?> {
        val styles = mutableMapOf<String, Any?>()

        styleString.split(";").forEach { declaration ->
            val parts = declaration.split(":", limit = 2)
            if (parts.size == 2) {
                val property = parts[0].trim()
                val value = parts[1].trim()
                styles[property] = convertValue(property, value)
            }
        }

        return styles
    }

    /**
     * 转换属性值
     */
    fun convertValue(property: String, value: String): Any? {
        return when (property) {
            "color", "background-color", "border-color" -> parseColor(value)
            "font-size", "width", "height", "margin", "padding",
                     "margin-left", "margin-right", "margin-top", "margin-bottom",
                     "padding-left", "padding-right", "padding-top", "padding-bottom",
                     "border-radius" -> convertUnit(value)
            "display" -> value
            "flex-direction" -> if (value == "column") 1 else 0
            "justify-content" -> parseJustifyContent(value)
            "align-items" -> parseAlignItems(value)
            "flex" -> value.toIntOrNull()
            "text-align" -> value
            "opacity" -> value.toFloatOrNull()
            else -> value
        }
    }

    /**
     * 解析颜色
     */
    private fun parseColor(colorStr: String): Int {
        return try {
            Color.parseColor(colorStr)
        } catch (e: Exception) {
            Color.BLACK
        }
    }

    /**
     * 转换单位
     */
    fun convertUnit(value: String): Number {
        return when {
            value.endsWith("rpx") -> {
                val number = value.removeSuffix("rpx").toDoubleOrNull() ?: 0.0
                (number * screenWidth / 750).toInt()
            }
            value.endsWith("px") -> {
                value.removeSuffix("px").toDoubleOrNull()?.toInt() ?: 0
            }
            value.endsWith("%") -> {
                value.removeSuffix("%").toDoubleOrNull() ?: 0.0
            }
            value == "match_parent" -> ViewGroup.LayoutParams.MATCH_PARENT
            value == "wrap_content" -> ViewGroup.LayoutParams.WRAP_CONTENT
            else -> value.toIntOrNull() ?: 0
        }
    }

    /**
     * 解析 justify-content
     */
    private fun parseJustifyContent(value: String): Int {
        return when (value) {
            "flex-start" -> android.view.Gravity.START
            "center" -> android.view.Gravity.CENTER
            "flex-end" -> android.view.Gravity.END
            "space-between" -> android.view.Gravity.CENTER_HORIZONTAL
            "space-around" -> android.view.Gravity.CENTER_HORIZONTAL
            else -> android.view.Gravity.START
        }
    }

    /**
     * 解析 align-items
     */
    private fun parseAlignItems(value: String): Int {
        return when (value) {
            "stretch" -> android.view.Gravity.TOP
            "flex-start" -> android.view.Gravity.TOP
            "center" -> android.view.Gravity.CENTER_VERTICAL
            "flex-end" -> android.view.Gravity.BOTTOM
            else -> android.view.Gravity.TOP
        }
    }
}

/**
 * 样式计算器
 */
class StyleCalculator(
    private val globalStyles: Map<String, Map<String, Any?>>,
    private val styleParser: StyleParser = StyleParser()
) {

    /**
     * 计算元素的最终样式
     */
    fun computeStyle(classes: List<String>, inlineStyle: String?): Map<String, Any?> {
        val result = mutableMapOf<String, Any?>()

        // 应用类名样式
        for (className in classes) {
            globalStyles[className]?.let {
                result.putAll(it)
            }
        }

        // 应用内联样式（优先级最高）
        inlineStyle?.let {
            val inlineStyles = styleParser.parseStyleDeclaration(it)
            result.putAll(inlineStyles)
        }

        return result
    }
}