import Foundation

/// 字符串插值扩展
extension String {
    
    /// 安全地插入字符串
    func inserting(_ other: String, at index: Int) -> String {
        guard index >= 0 && index <= count else { return self }
        
        let startIndex = self.startIndex
        let endIndex = self.index(startIndex, offsetBy: index)
        
        var result = self
        result.insert(contentsOf: other, at: endIndex)
        
        return result
    }
    
    /// 重复字符串
    func repeated(_ count: Int) -> String {
        return String(repeating: self, count: count)
    }
    
    /// 移除前后空白和换行
    func trimmed() -> String {
        return trimmingCharacters(in: .whitespacesAndNewlines)
    }
    
    /// 检查是否包含字符串（不区分大小写）
    func containsIgnoringCase(_ other: String) -> Bool {
        return lowercased().contains(other.lowercased())
    }
    
    /// 将下划线命名转换为驼峰命名
    func snakeCaseToCamelCase() -> String {
        let parts = split(separator: "_")
        if parts.isEmpty { return self }
        
        var result = String(parts[0]).lowercased()
        for part in parts.dropFirst() {
            result += String(part).capitalized
        }
        
        return result
    }
    
    /// 将驼峰命名转换为下划线命名
    func camelCaseToSnakeCase() -> String {
        var result = ""
        for char in self {
            if char.isUppercase && !result.isEmpty {
                result += "_"
            }
            result += String(char).lowercased()
        }
        return result
    }
    
    /// 将 kebab-case 转换为 camelCase
    func kebabCaseToCamelCase() -> String {
        let parts = split(separator: "-")
        if parts.isEmpty { return self }
        
        var result = String(parts[0]).lowercased()
        for part in parts.dropFirst() {
            result += String(part).capitalized
        }
        
        return result
    }
}

/// 字符串字面量扩展
extension String.StringInterpolation {
    
    /// 安全插值
    mutating func appendInterpolation(_ value: Any?, default defaultValue: String = "") {
        appendLiteral(value.map { "\($0)" } ?? defaultValue)
    }
    
    /// 可选插值
    mutating func appendInterpolation(optional value: Any?) {
        if let value = value {
            appendLiteral("\(value)")
        }
    }
}

/// 字符串验证扩展
extension String {
    
    /// 是否是有效的 URL
    var isValidURL: Bool {
        guard let url = URL(string: self) else { return false }
        return url.scheme != nil && url.host != nil
    }
    
    /// 是否是有效的邮箱
    var isValidEmail: Bool {
        let emailRegex = "[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,64}"
        let predicate = NSPredicate(format: "SELF MATCHES %@", emailRegex)
        return predicate.evaluate(with: self)
    }
    
    /// 是否是有效的手机号
    var isValidPhoneNumber: Bool {
        let phoneRegex = "^1[3-9]\\d{9}$"
        let predicate = NSPredicate(format: "SELF MATCHES %@", phoneRegex)
        return predicate.evaluate(with: self)
    }
    
    /// 是否是纯数字
    var isNumeric: Bool {
        return !isEmpty && range(of: "[^0-9]", options: .regularExpression) == nil
    }
}
