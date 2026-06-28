package com.microapp.runtime.rendering

/**
 * 事件类型
 */
enum class MpEventType(val value: String) {
    TAP("tap"),
    LONGPRESS("longpress"),
    TOUCHSTART("touchstart"),
    TOUCHMOVE("touchmove"),
    TOUCHEND("touchend"),
    INPUT("input"),
    CHANGE("change"),
    FOCUS("focus"),
    BLUR("blur"),
    CONFIRM("confirm")
}

/**
 * 小程序事件
 */
data class MpEvent(
    val type: MpEventType,
    val target: EventTarget,
    val currentTarget: EventTarget,
    val detail: Map<String, Any?> = emptyMap(),
    val touches: List<Map<String, Any?>> = emptyList(),
    val timestamp: Long = System.currentTimeMillis()
)

/**
 * 事件目标
 */
data class EventTarget(
    val id: String?,
    val tagName: String,
    val dataset: Map<String, Any?> = emptyMap()
)

/**
 * 事件分发器
 */
class EventDispatcher(private val context: PageContext) {

    private val eventHandlers = mutableMapOf<MpEventType, String>()

    /**
     * 绑定事件
     */
    fun bind(event: MpEventType, handler: String) {
        eventHandlers[event] = handler
    }

    /**
     * 触发事件
     */
    fun dispatch(event: MpEvent) {
        val handlerName = eventHandlers[event.type] ?: return
        context.callMethod(handlerName, mapOf("detail" to event.detail))
    }

    /**
     * 处理点击事件
     */
    fun handleTap(view: android.view.View, handler: String) {
        view.setOnClickListener {
            val target = EventTarget(
                id = view.getTag(android.R.id) as? String,
                tagName = view.javaClass.simpleName.lowercase()
            )

            val event = MpEvent(
                type = MpEventType.TAP,
                target = target,
                currentTarget = target
            )

            context.callMethod(handler, mapOf("detail" to emptyMap<String, Any?>()))
        }
    }

    /**
     * 处理输入事件
     */
    fun handleInput(view: android.widget.EditText, handler: String) {
        view.addTextChangedListener(object : android.text.TextWatcher {
            override fun beforeTextChanged(s: CharSequence?, start: Int, count: Int, after: Int) {}
            override fun onTextChanged(s: CharSequence?, start: Int, before: Int, count: Int) {}
            override fun afterTextChanged(s: android.text.Editable?) {
                val target = EventTarget(
                    id = view.getTag(android.R.id) as? String,
                    tagName = "input"
                )

                val event = MpEvent(
                    type = MpEventType.INPUT,
                    target = target,
                    currentTarget = target,
                    detail = mapOf("value" to s?.toString())
                )

                context.callMethod(handler, mapOf("detail" to event.detail))
            }
        })
    }
}