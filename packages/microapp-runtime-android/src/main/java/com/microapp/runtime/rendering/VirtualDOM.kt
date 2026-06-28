package com.microapp.runtime.rendering

/**
 * 虚拟 DOM 节点
 */
data class VNode(
    val tag: String,
    var key: String? = null,
    var attrs: MutableMap<String, Any?> = mutableMapOf(),
    var children: MutableList<VNode> = mutableListOf(),
    var text: String? = null
) {
    companion object {
        fun text(content: String): VNode = VNode(tag = "text").apply {
            text = content
        }

        fun element(tag: String, block: VNode.() -> Unit = {}): VNode {
            return VNode(tag = tag).apply(block)
        }
    }
}

/**
 * 虚拟 DOM 差异算法
 */
object VDomDiff {

    /**
     * 计算差异
     */
    fun diff(old: VNode?, new: VNode?): List<VNodePatch> {
        if (old == null && new == null) return emptyList()
        if (old == null) return listOf(VNodePatch.Insert(new!!))
        if (new == null) return listOf(VNodePatch.Remove(old))

        if (old.tag != new.tag) {
            return listOf(VNodePatch.Replace(new))
        }

        val patches = mutableListOf<VNodePatch>()

        // 属性差异
        val attrPatches = diffAttributes(old.attrs, new.attrs)
        if (attrPatches.isNotEmpty()) {
            patches.add(VNodePatch.Attributes(attrPatches))
        }

        // 子节点差异
        val childPatches = diffChildren(old.children, new.children)
        if (childPatches.isNotEmpty()) {
            patches.add(VNodePatch.Children(childPatches))
        }

        // 文本差异
        if (old.text != new.text) {
            patches.add(VNodePatch.Text(new.text ?: ""))
        }

        return patches
    }

    private fun diffAttributes(
        old: Map<String, Any?>,
        new: Map<String, Any?>
    ): Map<String, Any?> {
        val patches = mutableMapOf<String, Any?>()

        // 新增或修改的属性
        for ((key, value) in new) {
            if (old[key] != value) {
                patches[key] = value
            }
        }

        // 删除的属性
        for (key in old.keys) {
            if (!new.containsKey(key)) {
                patches[key] = null
            }
        }

        return patches
    }

    private fun diffChildren(
        old: List<VNode>,
        new: List<VNode>
    ): List<IndexedValue<List<VNodePatch>>> {
        val patches = mutableListOf<IndexedValue<List<VNodePatch>>>()

        val maxLen = maxOf(old.size, new.size)

        for (i in 0 until maxLen) {
            val oldChild = old.getOrNull(i)
            val newChild = new.getOrNull(i)
            val childPatches = diff(oldChild, newChild)

            if (childPatches.isNotEmpty()) {
                patches.add(IndexedValue(i, childPatches))
            }
        }

        return patches
    }
}

/**
 * 虚拟 DOM 补丁
 */
sealed class VNodePatch {
    data class Replace(val newNode: VNode) : VNodePatch()
    data class Insert(val node: VNode) : VNodePatch()
    data class Remove(val node: VNode) : VNodePatch()
    data class Attributes(val attrs: Map<String, Any?>) : VNodePatch()
    data class Children(val patches: List<IndexedValue<List<VNodePatch>>>) : VNodePatch()
    data class Text(val newText: String) : VNodePatch()
}