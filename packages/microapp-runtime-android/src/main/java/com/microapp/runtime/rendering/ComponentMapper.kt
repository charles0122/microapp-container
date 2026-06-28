package com.microapp.runtime.rendering

import android.content.Context
import android.view.View
import android.view.ViewGroup
import android.widget.*
import com.microapp.runtime.runtime.PageContext

/**
 * 组件映射器接口
 */
interface ComponentMapper {
    fun mapToView(node: VNode, context: PageContext, parent: ViewGroup?): View
}

/**
 * 组件映射管理器
 */
object ComponentMapperManager {
    private val mappers = mutableMapOf<String, ComponentMapper>()

    init {
        registerDefaults()
    }

    private fun registerDefaults() {
        register("view", ViewMapper())
        register("text", TextMapper())
        register("button", ButtonMapper())
        register("image", ImageMapper())
        register("input", InputMapper())
        register("textarea", TextAreaMapper())
        register("checkbox", CheckboxMapper())
        register("switch", SwitchMapper())
        register("scroll-view", ScrollViewMapper())
        register("swiper", SwiperMapper())
        register("navigator", NavigatorMapper())
        register("icon", IconMapper())
        register("progress", ProgressMapper())
        register("rich-text", RichTextMapper())
    }

    fun register(tag: String, mapper: ComponentMapper) {
        mappers[tag] = mapper
    }

    fun get(tag: String): ComponentMapper? = mappers[tag]
}

/**
 * View 组件映射器
 */
class ViewMapper : ComponentMapper {
    override fun mapToView(node: VNode, context: PageContext, parent: ViewGroup?): View {
        val view = LinearLayout(context).apply {
            orientation = LinearLayout.VERTICAL
            layoutParams = ViewGroup.LayoutParams(
                ViewGroup.LayoutParams.MATCH_PARENT,
                ViewGroup.LayoutParams.WRAP_CONTENT
            )
        }

        applyCommonAttributes(view, node, context)
        applyStyles(view, node, context)

        // 添加子视图
        for (child in node.children) {
            val childView = ComponentMapperManager.get(child.tag)?.mapToView(child, context, view)
            childView?.let {
                view.addView(it)
            }
        }

        return view
    }

    protected fun applyCommonAttributes(view: View, node: VNode, context: PageContext) {
        // ID
        node.attrs["id"]?.toString()?.let { id ->
            view.id = View.generateViewId()
            view.setTag(View.generateViewId(), id)
        }

        // 隐藏
        (node.attrs["hidden"] as? Boolean)?.let {
            view.visibility = if (it) View.GONE else View.VISIBLE
        }

        // 类名
        (node.attrs["class"] as? String)?.let { className ->
            context.applyClassName(view, className)
        }

        // 内联样式
        (node.attrs["style"] as? String)?.let { style ->
            context.applyStyle(view, style)
        }
    }

    protected fun applyStyles(view: View, node: VNode, context: PageContext) {
        val style = node.attrs["style"] as? Map<String, Any?> ?: return

        // 宽度
        (style["width"] as? Number)?.let {
            view.layoutParams = view.layoutParams ?: ViewGroup.LayoutParams(
                ViewGroup.LayoutParams.WRAP_CONTENT,
                ViewGroup.LayoutParams.WRAP_CONTENT
            )
            view.layoutParams.width = it.toInt()
        }

        // 高度
        (style["height"] as? Number)?.let {
            view.layoutParams = view.layoutParams ?: ViewGroup.LayoutParams(
                ViewGroup.LayoutParams.WRAP_CONTENT,
                ViewGroup.LayoutParams.WRAP_CONTENT
            )
            view.layoutParams.height = it.toInt()
        }

        // 背景色
        (style["background-color"] as? Int)?.let {
            view.setBackgroundColor(it)
        }

        // 圆角
        (style["border-radius"] as? Number)?.let {
            view.background = android.graphics.drawable.GradientDrawable().apply {
                cornerRadius = it.toFloat()
                setColor((style["background-color"] as? Int) ?: 0)
            }
        }
    }
}

/**
 * Text 组件映射器
 */
class TextMapper : ComponentMapper {
    override fun mapToView(node: VNode, context: PageContext, parent: ViewGroup?): View {
        val textView = TextView(context).apply {
            layoutParams = ViewGroup.LayoutParams(
                ViewGroup.LayoutParams.WRAP_CONTENT,
                ViewGroup.LayoutParams.WRAP_CONTENT
            )
        }

        // 文本内容
        val text = buildString {
            for (child in node.children) {
                when (child.tag) {
                    "text" -> append(child.text ?: "")
                    else -> {
                        // 处理插值表达式
                        if (child.children.isNotEmpty()) {
                            append(context.evaluateExpression(child.children[0].tag))
                        }
                    }
                }
            }
        }
        textView.text = text

        applyCommonAttributes(textView, node, context)
        applyTextStyles(textView, node)

        return textView
    }

    private fun applyTextStyles(textView: TextView, node: VNode) {
        val style = node.attrs["style"] as? Map<String, Any?> ?: return

        // 字号
        (style["font-size"] as? Number)?.let {
            textView.textSize = it.toFloat()
        }

        // 颜色
        (style["color"] as? Int)?.let {
            textView.setTextColor(it)
        }

        // 对齐
        when (style["text-align"]) {
            "center" -> textView.gravity = android.view.Gravity.CENTER_HORIZONTAL
            "right" -> textView.gravity = android.view.Gravity.END
            else -> textView.gravity = android.view.Gravity.START
        }
    }
}

/**
 * Button 组件映射器
 */
class ButtonMapper : ComponentMapper {
    override fun mapToView(node: VNode, context: PageContext, parent: ViewGroup?): View {
        val button = Button(context).apply {
            layoutParams = ViewGroup.LayoutParams(
                ViewGroup.LayoutParams.WRAP_CONTENT,
                ViewGroup.LayoutParams.WRAP_CONTENT
            )
        }

        // 按钮文本
        val buttonText = buildString {
            for (child in node.children) {
                if (child.tag == "text") {
                    append(child.text ?: "")
                }
            }
        }
        button.text = buttonText

        // 点击事件
        (node.attrs["bindtap"] as? String)?.let { handler ->
            button.setOnClickListener {
                context.callMethod(handler)
            }
        }

        applyCommonAttributes(button, node, context)

        return button
    }
}

/**
 * Image 组件映射器
 */
class ImageMapper : ComponentMapper {
    override fun mapToView(node: VNode, context: PageContext, parent: ViewGroup?): View {
        val imageView = ImageView(context).apply {
            layoutParams = ViewGroup.LayoutParams(
                ViewGroup.LayoutParams.WRAP_CONTENT,
                ViewGroup.LayoutParams.WRAP_CONTENT
            )
            scaleType = ImageView.ScaleType.FIT_CENTER
        }

        // 图片源
        (node.attrs["src"] as? String)?.let { src ->
            // TODO: 加载图片
            // context.loadImage(imageView, src)
        }

        applyCommonAttributes(imageView, node, context)

        return imageView
    }
}

/**
 * Input 组件映射器
 */
class InputMapper : ComponentMapper {
    override fun mapToView(node: VNode, context: PageContext, parent: ViewGroup?): View {
        val editText = EditText(context).apply {
            layoutParams = ViewGroup.LayoutParams(
                ViewGroup.LayoutParams.MATCH_PARENT,
                ViewGroup.LayoutParams.WRAP_CONTENT
            )
        }

        // 占位符
        (node.attrs["placeholder"] as? String)?.let {
            editText.hint = it
        }

        // 输入事件
        (node.attrs["bindinput"] as? String)?.let { handler ->
            editText.addTextChangedListener(object : android.text.TextWatcher {
                override fun beforeTextChanged(s: CharSequence?, start: Int, count: Int, after: Int) {}
                override fun onTextChanged(s: CharSequence?, start: Int, before: Int, count: Int) {}
                override fun afterTextChanged(s: android.text.Editable?) {
                    context.callMethod(handler, mapOf("value" to (s?.toString() ?: "")))
                }
            })
        }

        applyCommonAttributes(editText, node, context)

        return editText
    }
}

/**
 * Checkbox 组件映射器
 */
class CheckboxMapper : ComponentMapper {
    override fun mapToView(node: VNode, context: PageContext, parent: ViewGroup?): View {
        val checkBox = CheckBox(context).apply {
            layoutParams = ViewGroup.LayoutParams(
                ViewGroup.LayoutParams.WRAP_CONTENT,
                ViewGroup.LayoutParams.WRAP_CONTENT
            )
        }

        // 选中状态
        (node.attrs["checked"] as? Boolean)?.let {
            checkBox.isChecked = it
        }

        // 变更事件
        (node.attrs["bindchange"] as? String)?.let { handler ->
            checkBox.setOnCheckedChangeListener { _, isChecked ->
                context.callMethod(handler, mapOf("value" to isChecked))
            }
        }

        applyCommonAttributes(checkBox, node, context)

        return checkBox
    }
}

/**
 * Switch 组件映射器
 */
class SwitchMapper : ComponentMapper {
    override fun mapToView(node: VNode, context: PageContext, parent: ViewGroup?): View {
        val switch = Switch(context).apply {
            layoutParams = ViewGroup.LayoutParams(
                ViewGroup.LayoutParams.WRAP_CONTENT,
                ViewGroup.LayoutParams.WRAP_CONTENT
            )
        }

        // 选中状态
        (node.attrs["checked"] as? Boolean)?.let {
            switch.isChecked = it
        }

        // 变更事件
        (node.attrs["bindchange"] as? String)?.let { handler ->
            switch.setOnCheckedChangeListener { _, isChecked ->
                context.callMethod(handler, mapOf("value" to isChecked))
            }
        }

        applyCommonAttributes(switch, node, context)

        return switch
    }
}

/**
 * ScrollView 组件映射器
 */
class ScrollViewMapper : ComponentMapper {
    override fun mapToView(node: VNode, context: PageContext, parent: ViewGroup?): View {
        val scrollView = ScrollView(context).apply {
            layoutParams = ViewGroup.LayoutParams(
                ViewGroup.LayoutParams.MATCH_PARENT,
                ViewGroup.LayoutParams.WRAP_CONTENT
            )
        }

        // 子视图容器
        val container = LinearLayout(context).apply {
            orientation = LinearLayout.VERTICAL
            layoutParams = ViewGroup.LayoutParams(
                ViewGroup.LayoutParams.MATCH_PARENT,
                ViewGroup.LayoutParams.WRAP_CONTENT
            )
        }

        for (child in node.children) {
            val childView = ComponentMapperManager.get(child.tag)?.mapToView(child, context, container)
            childView?.let {
                container.addView(it)
            }
        }

        scrollView.addView(container)

        return scrollView
    }
}

/**
 * TextArea 组件映射器
 */
class TextAreaMapper : ComponentMapper {
    override fun mapToView(node: VNode, context: PageContext, parent: ViewGroup?): View {
        val editText = EditText(context).apply {
            layoutParams = ViewGroup.LayoutParams(
                ViewGroup.LayoutParams.MATCH_PARENT,
                ViewGroup.LayoutParams.WRAP_CONTENT
            )
            minLines = 3
        }

        // 占位符
        (node.attrs["placeholder"] as? String)?.let {
            editText.hint = it
        }

        applyCommonAttributes(editText, node, context)

        return editText
    }
}

/**
 * Swiper 组件映射器
 */
class SwiperMapper : ComponentMapper {
    override fun mapToView(node: VNode, context: PageContext, parent: ViewGroup?): View {
        val viewPager = ViewPager(context).apply {
            layoutParams = ViewGroup.LayoutParams(
                ViewGroup.LayoutParams.MATCH_PARENT,
                ViewGroup.LayoutParams.WRAP_CONTENT
            )
        }

        applyCommonAttributes(viewPager, node, context)

        return viewPager
    }
}

/**
 * Navigator 组件映射器
 */
class NavigatorMapper : ComponentMapper {
    override fun mapToView(node: VNode, context: PageContext, parent: ViewGroup?): View {
        val textView = TextView(context).apply {
            layoutParams = ViewGroup.LayoutParams(
                ViewGroup.LayoutParams.WRAP_CONTENT,
                ViewGroup.LayoutParams.WRAP_CONTENT
            )
            text = "navigator"
        }

        (node.attrs["url"] as? String)?.let { url ->
            textView.setOnClickListener {
                context.navigateTo(url)
            }
        }

        applyCommonAttributes(textView, node, context)

        return textView
    }
}

/**
 * Icon 组件映射器
 */
class IconMapper : ComponentMapper {
    override fun mapToView(node: VNode, context: PageContext, parent: ViewGroup?): View {
        val imageView = ImageView(context).apply {
            layoutParams = ViewGroup.LayoutParams(
                ViewGroup.LayoutParams.WRAP_CONTENT,
                ViewGroup.LayoutParams.WRAP_CONTENT
            )
            scaleType = ImageView.ScaleType.FIT_CENTER
        }

        (node.attrs["type"] as? String)?.let { type ->
            // TODO: 根据 icon type 加载对应图标
        }

        applyCommonAttributes(imageView, node, context)

        return imageView
    }
}

/**
 * Progress 组件映射器
 */
class ProgressMapper : ComponentMapper {
    override fun mapToView(node: VNode, context: PageContext, parent: ViewGroup?): View {
        val progressBar = ProgressBar(context, null, android.R.attr.progressBarStyleHorizontal).apply {
            layoutParams = ViewGroup.LayoutParams(
                ViewGroup.LayoutParams.MATCH_PARENT,
                ViewGroup.LayoutParams.WRAP_CONTENT
            )
        }

        (node.attrs["percent"] as? Number)?.let {
            progressBar.progress = it.toInt()
        }

        applyCommonAttributes(progressBar, node, context)

        return progressBar
    }
}

/**
 * RichText 组件映射器
 */
class RichTextMapper : ComponentMapper {
    override fun mapToView(node: VNode, context: PageContext, parent: ViewGroup?): View {
        val textView = TextView(context).apply {
            layoutParams = ViewGroup.LayoutParams(
                ViewGroup.LayoutParams.WRAP_CONTENT,
                ViewGroup.LayoutParams.WRAP_CONTENT
            )
        }

        (node.attrs["nodes"] as? String)?.let { nodes ->
            // TODO: 解析 rich-text nodes
            textView.text = nodes
        }

        applyCommonAttributes(textView, node, context)

        return textView
    }
}