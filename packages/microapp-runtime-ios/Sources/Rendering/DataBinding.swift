import Foundation

/// 数据绑定引擎
public class DataBinding {
    public weak var context: PageContext?
    
    public init() {}
    
    /// 编译表达式
    public func compile(_ expression: String) -> (Any?) -> Any? {
        return { [weak self] scope in
            guard let self = self else { return nil }
            return self.evaluate(expression, scope: scope)
        }
    }
    
    /// 执行表达式
    public func evaluate(_ expression: String, scope: Any? = nil) -> Any? {
        // 移除双花括号
        var expr = expression.trimmingCharacters(in: .whitespaces)
        if expr.hasPrefix("{{") && expr.hasSuffix("}}") {
            expr = String(expr.dropFirst(2).dropLast(2)).trimmingCharacters(in: .whitespaces)
        }
        
        // 处理空表达式
        if expr.isEmpty {
            return nil
        }
        
        // 处理字符串字面量
        if expr.hasPrefix("'") && expr.hasSuffix("'") {
            return String(expr.dropFirst().dropLast())
        }
        
        if expr.hasPrefix("\"") && expr.hasSuffix("\"") {
            return String(expr.dropFirst().dropLast())
        }
        
        // 处理数字
        if let number = Double(expr) {
            return number
        }
        
        // 处理布尔值
        if expr == "true" { return true }
        if expr == "false" { return false }
        if expr == "null" { return nil }
        if expr == "undefined" { return nil }
        
        // 处理三元运算
        if expr.contains("?") && expr.contains(":") {
            return evaluateTernary(expr, scope: scope)
        }
        
        // 处理二元运算
        if let result = evaluateBinaryOperation(expr, scope: scope) {
            return result
        }
        
        // 处理属性访问
        if expr.contains(".") {
            return evaluatePropertyAccess(expr, scope: scope)
        }
        
        // 处理数组访问
        if expr.contains("[") && expr.contains("]") {
            return evaluateArrayAccess(expr, scope: scope)
        }
        
        // 从 data 中获取
        return context?.data[expr]
    }
    
    /// 评估属性访问
    public func evaluatePropertyAccess(_ expr: String, scope: Any?) -> Any? {
        let parts = expr.split(separator: ".").map { String($0) }
        var current: Any = scope ?? context?.data as Any? ?? [:]
        
        for (index, part) in parts.enumerated() {
            // 处理函数调用
            if part.contains("(") && part.contains(")") {
                let funcResult = evaluateFunctionCall(part, object: current)
                current = funcResult ?? NSNull()
                continue
            }
            
            if let dict = current as? [String: Any] {
                current = dict[part] as Any? ?? NSNull()
            } else if let obj = current as? NSObject {
                let safeKey = part.replacingOccurrences(of: "?", with: "")
                current = obj.value(forKey: safeKey) as Any? ?? NSNull()
            } else {
                return nil
            }
            
            // 如果当前值为空且不是最后一个部分，返回空
            if current is NSNull && index < parts.count - 1 {
                return nil
            }
        }
        
        return current is NSNull ? nil : current
    }
    
    /// 评估函数调用
    private func evaluateFunctionCall(_ expr: String, object: Any) -> Any? {
        // 解析函数调用表达式，如 item.getName()
        let pattern = #"([a-zA-Z0-9_.]+)\((.*)\)"#
        guard let regex = try? NSRegularExpression(pattern: pattern) else {
            return nil
        }
        
        let range = NSRange(expr.startIndex..., in: expr)
        guard let match = regex.firstMatch(in: expr, range: range) else {
            return nil
        }
        
        guard let funcNameRange = Range(match.range(at: 1), in: expr) else {
            return nil
        }
        
        let funcName = String(expr[funcNameRange])
        
        // 解析参数
        var args: [Any] = []
        if match.numberOfRanges > 2,
           let argsRange = Range(match.range(at: 2), in: expr) {
            let argsString = String(expr[argsRange])
            args = parseArguments(argsString)
        }
        
        // 获取函数并调用
        var target: Any = object
        let funcParts = funcName.split(separator: ".")
        if funcParts.count > 1 {
            let path = funcParts.dropLast().map { String($0) }
            for part in path {
                if let dict = target as? [String: Any] {
                    target = dict[part] as Any? ?? NSNull()
                }
            }
        }
        
        let methodName = String(funcParts.last ?? "")
        
        // 尝试调用
        if let dict = target as? [String: Any],
           let method = dict[methodName] as? ([Any]) -> Any {
            return method(args)
        }
        
        if let nsObject = target as? NSObject,
           let method = nsObject.value(forKey: methodName) {
            return method
        }
        
        return nil
    }
    
    /// 解析函数参数
    private func parseArguments(_ argsString: String) -> [Any] {
        var args: [Any] = []
        var current = ""
        var inString = false
        var stringChar: Character = " "
        
        for char in argsString {
            if !inString && (char == "\"" || char == "'") {
                inString = true
                stringChar = char
                current.append(char)
            } else if inString && char == stringChar {
                inString = false
                current.append(char)
            } else if !inString && char == "," {
                let arg = current.trimmingCharacters(in: .whitespaces)
                if !arg.isEmpty {
                    args.append(arg)
                }
                current = ""
            } else {
                current.append(char)
            }
        }
        
        if !current.isEmpty {
            args.append(current.trimmingCharacters(in: .whitespaces))
        }
        
        return args
    }
    
    /// 评估数组访问
    private func evaluateArrayAccess(_ expr: String, scope: Any?) -> Any? {
        let pattern = #"([a-zA-Z0-9_.]+)\[(.+)\]"#
        guard let regex = try? NSRegularExpression(pattern: pattern) else {
            return nil
        }
        
        let range = NSRange(expr.startIndex..., in: expr)
        guard let match = regex.firstMatch(in: expr, range: range) else {
            return nil
        }
        
        guard let arrayNameRange = Range(match.range(at: 1), in: expr),
              let indexRange = Range(match.range(at: 2), in: expr) else {
            return nil
        }
        
        let arrayName = String(expr[arrayNameRange])
        let indexExpr = String(expr[indexRange])
        
        guard let array = evaluatePropertyAccess(arrayName, scope: scope) as? [Any],
              let index = evaluate(indexExpr, scope: scope) as? Int else {
            return nil
        }
        
        guard index >= 0 && index < array.count else {
            return nil
        }
        
        return array[index]
    }
    
    /// 处理三元运算
    public func evaluateTernary(_ expr: String, scope: Any? = nil) -> Any? {
        // 找到最外层的 ? 和 :
        var depth = 0
        var questionIndex: Int?
        var colonIndex: Int?
        
        for (i, char) in expr.enumerated() {
            if char == "(" || char == "[" {
                depth += 1
            } else if char == ")" || char == "]" {
                depth -= 1
            } else if char == "?" && depth == 0 && questionIndex == nil {
                questionIndex = i
            } else if char == ":" && depth == 0 && questionIndex != nil {
                colonIndex = i
                break
            }
        }
        
        guard let qIdx = questionIndex, let cIdx = colonIndex else {
            return evaluate(expr, scope: scope)
        }
        
        let condition = String(expr[..<qIdx]).trimmingCharacters(in: .whitespaces)
        let thenExpr = String(expr[expr.index(expr.startIndex, offsetBy: qIdx + 1)..<cIdx]).trimmingCharacters(in: .whitespaces)
        let elseExpr = String(expr[expr.index(expr.startIndex, offsetBy: cIdx + 1)...]).trimmingCharacters(in: .whitespaces)
        
        if let condValue = evaluate(condition, scope: scope) as? Bool, condValue {
            return evaluate(thenExpr, scope: scope)
        } else {
            return evaluate(elseExpr, scope: scope)
        }
    }
    
    /// 评估二元运算
    private func evaluateBinaryOperation(_ expr: String, scope: Any?) -> Any? {
        // 处理逻辑运算符
        let logicalOps = ["||", "&&"]
        for op in logicalOps {
            if let index = expr.range(of: op) {
                let left = String(expr[..<index.lowerBound]).trimmingCharacters(in: .whitespaces)
                let right = String(expr[index.upperBound...]).trimmingCharacters(in: .whitespaces)
                
                let leftValue = evaluate(left, scope: scope)
                let rightValue = evaluate(right, scope: scope)
                
                if op == "&&" {
                    if let lv = leftValue as? Bool, lv {
                        return rightValue
                    }
                    return false
                } else if op == "||" {
                    if let lv = leftValue as? Bool, lv {
                        return true
                    }
                    return rightValue ?? false
                }
            }
        }
        
        // 处理比较运算符
        let compareOps = ["==", "!=", ">=", "<=", ">", "<"]
        for op in compareOps {
            if let index = expr.range(of: op) {
                let left = String(expr[..<index.lowerBound]).trimmingCharacters(in: .whitespaces)
                let right = String(expr[index.upperBound...]).trimmingCharacters(in: .whitespaces)
                
                let leftValue = evaluate(left, scope: scope)
                let rightValue = evaluate(right, scope: scope)
                
                return compare(leftValue, rightValue, with: op)
            }
        }
        
        // 处理算术运算符
        let arithmeticOps = ["+", "-", "*", "/", "%"]
        for op in arithmeticOps {
            if let index = expr.range(of: op) {
                let left = String(expr[..<index.lowerBound]).trimmingCharacters(in: .whitespaces)
                let right = String(expr[index.upperBound...]).trimmingCharacters(in: .whitespaces)
                
                // 跳过字符串拼接
                if op == "+" {
                    let leftStr = evaluate(left, scope: scope) as? String
                    let rightStr = evaluate(right, scope: scope) as? String
                    if leftStr != nil || rightStr != nil {
                        return "\(leftStr ?? "")\(rightStr ?? "")"
                    }
                }
                
                if let leftNum = toNumber(evaluate(left, scope: scope)),
                   let rightNum = toNumber(evaluate(right, scope: scope)) {
                    switch op {
                    case "+": return leftNum + rightNum
                    case "-": return leftNum - rightNum
                    case "*": return leftNum * rightNum
                    case "/": return rightNum != 0 ? leftNum / rightNum : 0
                    case "%": return rightNum != 0 ? leftNum.truncatingRemainder(dividingBy: rightNum) : 0
                    default: break
                    }
                }
            }
        }
        
        return nil
    }
    
    /// 比较两个值
    private func compare(_ left: Any?, _ right: Any?, with op: String) -> Bool {
        switch op {
        case "==":
            return isEqual(left, right)
        case "!=":
            return !isEqual(left, right)
        case ">":
            if let l = toNumber(left), let r = toNumber(right) {
                return l > r
            }
            return false
        case "<":
            if let l = toNumber(left), let r = toNumber(right) {
                return l < r
            }
            return false
        case ">=":
            if let l = toNumber(left), let r = toNumber(right) {
                return l >= r
            }
            return false
        case "<=":
            if let l = toNumber(left), let r = toNumber(right) {
                return l <= r
            }
            return false
        default:
            return false
        }
    }
    
    /// 判断两个值是否相等
    private func isEqual(_ lhs: Any?, _ rhs: Any?) -> Bool {
        if lhs == nil && rhs == nil { return true }
        guard let l = lhs, let r = rhs else { return false }
        
        switch (l, r) {
        case let (lv as Bool, rv as Bool):
            return lv == rv
        case let (lv as Int, rv as Int):
            return lv == rv
        case let (lv as Double, rv as Double):
            return lv == rv
        case let (lv as String, rv as String):
            return lv == rv
        case let (lv as [Any], rv as [Any]):
            return NSArray(array: lv).isEqual(to: rv)
        case let (lv as [String: Any], rv as [String: Any]):
            return NSDictionary(dictionary: lv).isEqual(to: rv)
        default:
            return false
        }
    }
    
    /// 转换为数字
    private func toNumber(_ value: Any?) -> Double? {
        guard let v = value else { return nil }
        
        if let n = v as? Double { return n }
        if let n = v as? Int { return Double(n) }
        if let n = v as? String { return Double(n) }
        if let n = v as? Bool { return n ? 1 : 0 }
        
        return nil
    }
}
