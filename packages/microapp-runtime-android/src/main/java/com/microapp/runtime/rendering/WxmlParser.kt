package com.microapp.runtime.rendering

/**
 * WXML AST 节点
 */
sealed class WxmlNode {
    abstract val attributes: MutableMap<String, String>
    abstract val children: MutableList<WxmlNode>
    abstract val line: Int
    abstract val column: Int
}

/**
 * WXML 元素节点
 */
class WxmlElement(
    override val line: Int = 0,
    override val column: Int = 0
) : WxmlNode() {
    override val attributes: MutableMap<String, String> = mutableMapOf()
    override val children: MutableList<WxmlNode> = mutableListOf()

    var tagName: String = ""

    companion object {
        const val TYPE = "element"
    }
}

/**
 * WXML 文本节点
 */
class WxmlText(
    val content: String,
    override val line: Int = 0,
    override val column: Int = 0
) : WxmlNode() {
    override val attributes: MutableMap<String, String> = mutableMapOf()
    override val children: MutableList<WxmlNode> = mutableListOf()

    companion object {
        const val TYPE = "text"
    }
}

/**
 * WXML 插值表达式节点
 */
class WxmlInterpolation(
    val expression: String,
    override val line: Int = 0,
    override val column: Int = 0
) : WxmlNode() {
    override val attributes: MutableMap<String, String> = mutableMapOf()
    override val children: MutableList<WxmlNode> = mutableListOf()

    companion object {
        const val TYPE = "interpolation"
    }
}

/**
 * WXML 解析器
 */
class WxmlParser {

    /**
     * 解析 WXML 字符串为 AST
     */
    fun parse(wxml: String): WxmlElement {
        val root = WxmlElement()
        parseRecursive(wxml.trim(), root)
        return root
    }

    private fun parseRecursive(xml: String, parent: WxmlElement) {
        var remaining = xml.trim()

        while (remaining.isNotEmpty()) {
            // 跳过空白
            remaining = remaining.trimStart()
            if (remaining.isEmpty()) break

            // 处理注释
            if (remaining.startsWith("<!--")) {
                val endComment = remaining.indexOf("-->")
                if (endComment != -1) {
                    remaining = remaining.substring(endComment + 3)
                    continue
                }
            }

            // 处理文本
            val textStart = remaining.indexOf('<')
            if (textStart != 0) {
                val text = remaining.substring(0, textStart).trim()
                if (text.isNotEmpty() && !text.startsWith("{{")) {
                    // 检查是否包含插值表达式
                    parseInterpolations(text, parent)
                }
                remaining = if (textStart == -1) "" else remaining.substring(textStart)
                continue
            }

            // 处理标签
            val tagEnd = remaining.indexOf('>')
            if (tagEnd == -1) break

            val tagContent = remaining.substring(1, tagEnd).trim()
            remaining = remaining.substring(tagEnd + 1)

            // 解析标签名和属性
            val (tagName, attrs) = parseTag(tagContent)

            // 自闭合标签
            if (tagName.endsWith("/>")) {
                val element = WxmlElement(
                    line = 0,
                    column = 0
                ).apply {
                    this.tagName = tagName.removeSuffix("/").trim()
                    this.attributes.putAll(attrs)
                }
                parent.children.add(element)
                continue
            }

            // 结束标签
            if (tagName.startsWith("/")) {
                break
            }

            // 查找结束标签
            val closeTag = "</$tagName>"
            val closeIndex = remaining.indexOf(closeTag)

            val element = WxmlElement(line = 0, column = 0).apply {
                this.tagName = tagName
                this.attributes.putAll(attrs)
            }

            if (closeIndex != -1) {
                val content = remaining.substring(0, closeIndex)
                parseRecursive(content, element)
                remaining = remaining.substring(closeIndex + closeTag.length)
            }

            parent.children.add(element)
        }
    }

    /**
     * 解析标签和属性
     */
    private fun parseTag(tagContent: String): Pair<String, Map<String, String>> {
        val parts = tagContent.split(Regex("\\s+"))
        val tagName = parts.firstOrNull()?.trim() ?: ""
        val attrs = mutableMapOf<String, String>()

        if (parts.size > 1) {
            val attrString = parts.drop(1).joinToString(" ")
            parseAttributes(attrString, attrs)
        }

        return tagName to attrs
    }

    /**
     * 解析属性
     */
    private fun parseAttributes(attrString: String, attrs: MutableMap<String, String>) {
        val pattern = Regex("""(\w[\w-]*)(?:=(?:"([^"]*)"|'([^']*)'|(\S+)))?""")
        pattern.findAll(attrString).forEach { match ->
            val key = match.groupValues[1]
            val value = match.groupValues[2].ifEmpty {
                match.groupValues[3].ifEmpty {
                    match.groupValues[4]
                }
            }
            if (value.isNotEmpty()) {
                attrs[key] = value
            }
        }
    }

    /**
     * 解析插值表达式
     */
    private fun parseInterpolations(text: String, parent: WxmlElement) {
        val pattern = Regex("""\{\{([^}]+)\}\}|\{([^}]+)\}""")
        var lastIndex = 0

        pattern.findAll(text).forEach { match ->
            // 添加文本前缀
            if (match.range.first > lastIndex) {
                val prefix = text.substring(lastIndex, match.range.first)
                if (prefix.isNotBlank()) {
                    parent.children.add(WxmlText(prefix.trim()))
                }
            }

            // 添加插值表达式
            val expression = match.groupValues[1].ifEmpty { match.groupValues[2] }
            parent.children.add(WxmlInterpolation(expression.trim()))

            lastIndex = match.range.last + 1
        }

        // 添加剩余文本
        if (lastIndex < text.length) {
            val suffix = text.substring(lastIndex)
            if (suffix.isNotBlank()) {
                parent.children.add(WxmlText(suffix.trim()))
            }
        }
    }
}