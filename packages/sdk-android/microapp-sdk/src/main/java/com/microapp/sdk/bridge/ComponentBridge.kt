package com.microapp.sdk.bridge

import android.content.Context
import android.view.View
import android.view.ViewGroup
import android.widget.Button
import android.widget.TextView
import android.widget.ImageView
import android.widget.EditText
import android.widget.ScrollView
import android.widget.LinearLayout
import android.widget.FrameLayout
import com.microapp.sdk.util.Logger

class ComponentBridge(
    private val context: Context
) {

    fun createComponent(type: String, id: String, props: Map<String, Any?>): View? {
        Logger.d("ComponentBridge", "Creating component: $type, id: $id")

        return try {
            when (type) {
                "view" -> createView(props)
                "text" -> createText(props)
                "button" -> createButton(props)
                "image" -> createImage(props)
                "input" -> createInput(props)
                "scroll-view" -> createScrollView(props)
                "swiper" -> createSwiper(props)
                "navigator" -> createNavigator(props)
                else -> {
                    Logger.w("ComponentBridge", "Unknown component type: $type")
                    createView(props)
                }
            }
        } catch (e: Exception) {
            Logger.e("ComponentBridge", "Failed to create component: $type", e)
            null
        }
    }

    private fun createView(props: Map<String, Any?>): View {
        return FrameLayout(context).apply {
            layoutParams = createLayoutParams(props)
            props["style"]?.let { applyStyle(it as? Map<String, Any>) }
        }
    }

    private fun createText(props: Map<String, Any?>): TextView {
        return TextView(context).apply {
            layoutParams = createLayoutParams(props)
            text = props["text"] as? String ?: ""
            textSize = (props["fontSize"] as? Number)?.toFloat() ?: 14f
            (props["color"] as? String)?.let { setTextColor(parseColor(it)) }
            props["style"]?.let { applyStyle(it as? Map<String, Any>) }
        }
    }

    private fun createButton(props: Map<String, Any?>): Button {
        return Button(context).apply {
            layoutParams = createLayoutParams(props)
            text = props["text"] as? String ?: ""
            props["style"]?.let { applyStyle(it as? Map<String, Any>) }
        }
    }

    private fun createImage(props: Map<String, Any?>): ImageView {
        return ImageView(context).apply {
            layoutParams = createLayoutParams(props)
            scaleType = ImageView.ScaleType.FIT_CENTER
            props["style"]?.let { applyStyle(it as? Map<String, Any>) }
        }
    }

    private fun createInput(props: Map<String, Any?>): EditText {
        return EditText(context).apply {
            layoutParams = createLayoutParams(props)
            hint = props["placeholder"] as? String ?: ""
            props["style"]?.let { applyStyle(it as? Map<String, Any>) }
        }
    }

    private fun createScrollView(props: Map<String, Any?>): ScrollView {
        return ScrollView(context).apply {
            layoutParams = createLayoutParams(props)
            props["style"]?.let { applyStyle(it as? Map<String, Any>) }
        }
    }

    private fun createSwiper(props: Map<String, Any?>): View {
        return FrameLayout(context).apply {
            layoutParams = createLayoutParams(props)
            props["style"]?.let { applyStyle(it as? Map<String, Any>) }
        }
    }

    private fun createNavigator(props: Map<String, Any?>): View {
        return TextView(context).apply {
            layoutParams = createLayoutParams(props)
            text = props["content"] as? String ?: ""
            textSize = (props["fontSize"] as? Number)?.toFloat() ?: 14f
            (props["color"] as? String)?.let { setTextColor(parseColor(it)) }
            props["style"]?.let { applyStyle(it as? Map<String, Any>) }
        }
    }

    private fun createLayoutParams(props: Map<String, Any?>): ViewGroup.LayoutParams {
        val width = parseSize(props["width"])
        val height = parseSize(props["height"])
        val margin = (props["margin"] as? Number)?.toInt() ?: 0
        val padding = (props["padding"] as? Number)?.toInt() ?: 0
        val backgroundColor = props["backgroundColor"] as? String

        return ViewGroup.LayoutParams(width, height)
    }

    private fun View.applyStyle(style: Map<String, Any>?) {
        style ?: return

        (style["backgroundColor"] as? String)?.let {
            setBackgroundColor(parseColor(it))
        }

        (style["opacity"] as? Number)?.toFloat()?.let {
            alpha = it
        }

        (style["margin"] as? Number)?.toInt()?.let { margin ->
            (layoutParams as? ViewGroup.MarginLayoutParams)?.setMargins(margin, margin, margin, margin)
        }

        (style["padding"] as? Number)?.toInt()?.let {
            setPadding(it, it, it, it)
        }
    }

    private fun parseSize(value: Any?): Int {
        return when (value) {
            is String -> {
                when {
                    value == "match_parent" -> ViewGroup.LayoutParams.MATCH_PARENT
                    value == "wrap_content" -> ViewGroup.LayoutParams.WRAP_CONTENT
                    value.endsWith("px") -> value.removeSuffix("px").toIntOrNull() ?: ViewGroup.LayoutParams.WRAP_CONTENT
                    value.endsWith("rpx") -> {
                        val rpx = value.removeSuffix("rpx").toFloatOrNull() ?: 0f
                        (rpx * 0.5).toInt().coerceAtLeast(1)
                    }
                    else -> ViewGroup.LayoutParams.WRAP_CONTENT
                }
            }
            is Number -> value.toInt()
            else -> ViewGroup.LayoutParams.WRAP_CONTENT
        }
    }

    private fun parseColor(colorString: String): Int {
        return try {
            when {
                colorString.startsWith("#") -> {
                    val hex = colorString.removePrefix("#")
                    when (hex.length) {
                        6 -> android.graphics.Color.parseColor("#$hex")
                        8 -> {
                            val alpha = hex.substring(6, 8)
                            val rgb = hex.substring(0, 6)
                            android.graphics.Color.parseColor("#$alpha$rgb")
                        }
                        else -> android.graphics.Color.parseColor("#$hex")
                    }
                }
                colorString.startsWith("rgb") -> android.graphics.Color.parseColor(colorString)
                else -> android.graphics.Color.BLACK
            }
        } catch (e: Exception) {
            android.graphics.Color.BLACK
        }
    }

    fun updateComponent(view: View, props: Map<String, Any?>) {
        Logger.d("ComponentBridge", "Updating component: ${view.javaClass.simpleName}")

        when (view) {
            is TextView -> {
                props["text"]?.let { view.text = it.toString() }
                (props["color"] as? String)?.let { view.setTextColor(parseColor(it)) }
                (props["fontSize"] as? Number)?.toFloat()?.let { view.textSize = it }
            }
            is Button -> {
                props["text"]?.let { view.text = it.toString() }
            }
            is EditText -> {
                props["value"]?.let { view.setText(it.toString()) }
                props["placeholder"]?.let { view.hint = it.toString() }
            }
        }

        props["style"]?.let { applyStyle(view, it as? Map<String, Any>) }
    }

    fun setComponentEvent(view: View, eventType: String, handler: (Map<String, Any?>) -> Unit) {
        Logger.d("ComponentBridge", "Setting event: $eventType on ${view.javaClass.simpleName}")

        when (eventType) {
            "tap", "click" -> view.setOnClickListener { handler(mapOf("type" to eventType)) }
            "longpress" -> view.setOnLongClickListener {
                handler(mapOf("type" to eventType))
                true
            }
            "touchstart" -> view.setOnTouchListener { _, event ->
                handler(mapOf("type" to eventType, "x" to event.x, "y" to event.y))
                false
            }
            "touchmove" -> view.setOnTouchListener { _, event ->
                handler(mapOf("type" to eventType, "x" to event.x, "y" to event.y))
                false
            }
            "touchend" -> view.setOnTouchListener { _, event ->
                handler(mapOf("type" to eventType, "x" to event.x, "y" -> event.y))
                false
            }
            "change" -> if (view is EditText) {
                view.setOnFocusChangeListener { _, hasFocus ->
                    if (!hasFocus) {
                        handler(mapOf("type" to eventType, "value" to view.text.toString()))
                    }
                }
            }
            "input" -> if (view is EditText) {
                view.setOnFocusChangeListener { _, hasFocus ->
                    if (hasFocus) {
                        handler(mapOf("type" to eventType, "value" to view.text.toString()))
                    }
                }
            }
        }
    }
}