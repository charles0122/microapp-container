package com.microapp.runtime.rendering

/**
 * 数据绑定引擎
 */
class DataBinding(private var context: PageContext? = null) {

    /**
     * 编译表达式
     */
    fun compile(expression: String): (Any?) -> Any? {
        return { scope -> evaluate(expression, scope) }
    }

    /**
     * 评估表达式
     */
    fun evaluate(expression: String, scope: Any? = null): Any? {
        // 移除双花括号
        var expr = expression.trim()
        if (expr.startsWith("{{") && expr.endsWith("}}")) {
            expr = expr.drop(2).dropLast(2).trim()
        }

        // 字符串字面量
        if (expr.startsWith("'") && expr.endsWith("'")) {
            return expr.drop(1).dropLast(1)
        }
        if (expr.startsWith("\"") && expr.endsWith("\"")) {
            return expr.drop(1).dropLast(1)
        }

        // 数字
        expr.toIntOrNull()?.let { return it }
        expr.toDoubleOrNull()?.let { return it }

        // 布尔值
        if (expr == "true") return true
        if (expr == "false") return false

        // 三元运算
        if (expr.contains("?")) {
            return evaluateTernary(expr, scope)
        }

        // 算术运算
        if (expr.contains("+") || expr.contains("-") ||
            expr.contains("*") || expr.contains("/")) {
            return evaluateArithmetic(expr, scope)
        }

        // 比较运算
        if (expr.contains(">") || expr.contains("<") || expr.contains("==") ||
            expr.contains("!=") || expr.contains(">=") || expr.contains("<=")) {
            return evaluateComparison(expr, scope)
        }

        // 属性访问
        if (expr.contains(".")) {
            return evaluatePropertyAccess(expr, scope)
        }

        // 数组访问
        if (expr.contains("[")) {
            return evaluateArrayAccess(expr, scope)
        }

        // 从 data 中获取
        return getDataValue(expr)
    }

    private fun evaluateTernary(expr: String, scope: Any?): Any? {
        val parts = expr.split("?")
        if (parts.size != 2) return null

        val condition = parts[0].trim()
        val thenParts = parts[1].split(":")
        if (thenParts.size != 2) return null

        val thenExpr = thenParts[0].trim()
        val elseExpr = thenParts[1].trim()

        return if (evaluate(condition, scope) as? Boolean == true) {
            evaluate(thenExpr, scope)
        } else {
            evaluate(elseExpr, scope)
        }
    }

    private fun evaluateArithmetic(expr: String, scope: Any?): Any? {
        // 简单实现，实际应该更复杂
        val parts = expr.split("+", "-", "*", "/").map { it.trim() }
        if (parts.size != 2) return null

        val left = evaluate(parts[0], scope) as? Number ?: return null
        val right = evaluate(parts[1], scope) as? Number ?: return null

        return when {
            expr.contains("+") -> left.toDouble() + right.toDouble()
            expr.contains("-") -> left.toDouble() - right.toDouble()
            expr.contains("*") -> left.toDouble() * right.toDouble()
            expr.contains("/") && right.toDouble() != 0.0 -> left.toDouble() / right.toDouble()
            else -> null
        }
    }

    private fun evaluateComparison(expr: String, scope: Any?): Boolean {
        val operators = listOf(">=", "<=", "!=", "==", ">", "<")
        var operator: String? = null
        var index = -1

        for (op in operators) {
            val idx = expr.indexOf(op)
            if (idx != -1) {
                operator = op
                index = idx
                break
            }
        }

        if (operator == null || index == -1) return false

        val left = evaluate(expr.substring(0, index).trim(), scope)
        val right = evaluate(expr.substring(index + operator.length).trim(), scope)

        return when (operator) {
            ">" -> (left as? Number)?.toDouble()!! > (right as? Number)?.toDouble()!!
            "<" -> (left as? Number)?.toDouble()!! < (right as? Number)?.toDouble()!!
            ">=" -> (left as? Number)?.toDouble()!! >= (right as? Number)?.toDouble()!!
            "<=" -> (left as? Number)?.toDouble()!! <= (right as? Number)?.toDouble()!!
            "==" -> left == right
            "!=" -> left != right
            else -> false
        }
    }

    private fun evaluatePropertyAccess(expr: String, scope: Any?): Any? {
        val parts = expr.split(".")
        var current: Any? = scope ?: context?.data

        for (part in parts) {
            current = when (current) {
                is Map<*, *> -> (current as Map<String, Any?>)[part]
                is Any -> {
                    try {
                        val method = current.javaClass.getMethod("get${part.replaceFirstChar { it.uppercase() }}")
                        method.invoke(current)
                    } catch (e: Exception) {
                        try {
                            current.javaClass.getField(part).get(current)
                        } catch (e2: Exception) {
                            null
                        }
                    }
                }
                else -> null
            }
        }

        return current
    }

    private fun evaluateArrayAccess(expr: String, scope: Any?): Any? {
        val match = Regex("""(.+)\[(\d+)\]""").find(expr) ?: return null
        val array = evaluate(match.groupValues[1], scope)
        val index = match.groupValues[2].toIntOrNull() ?: return null

        return (array as? List<*>)?.getOrNull(index)
    }

    private fun getDataValue(key: String): Any? {
        return context?.data?.get(key)
    }
}