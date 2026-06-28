import Foundation

/// WXML 节点类型
public enum WxmlNodeType {
    case element(String)      // 元素节点，如 view, text
    case text(String)         // 文本节点
    case interpolation(String) // 插值表达式 {{}}
}

/// WXML AST 节点
public class WxmlNode {
    public let type: WxmlNodeType
    public var attributes: [String: String]
    public var children: [WxmlNode]
    public var line: Int
    public var column: Int
    
    public init(type: WxmlNodeType) {
        self.type = type
        self.attributes = [:]
        self.children = []
        self.line = 0
        self.column = 0
    }
    
    public convenience init(element tag: String) {
        self.init(type: .element(tag))
    }
    
    public convenience init(text content: String) {
        self.init(type: .text(content))
    }
    
    public convenience init(interpolation expr: String) {
        self.init(type: .interpolation(expr))
    }
}

/// WXML 解析器
public class WxmlParser {
    
    private var input: String
    private var currentIndex: String.Index
    private var line: Int = 1
    private var column: Int = 1
    
    public init() {
        self.input = ""
        self.currentIndex = "".startIndex
    }
    
    /// 解析 WXML 字符串
    public func parse(_ wxml: String) -> WxmlNode {
        self.input = wxml
        self.currentIndex = wxml.startIndex
        self.line = 1
        self.column = 1
        
        return parseNode()
    }
    
    /// 解析模板
    public func parseTemplates(_ wxml: String) -> [String: WxmlNode] {
        var templates: [String: WxmlNode] = [:]
        
        let templatePattern = #"<template\s+name\s*=\s*[\"']([^\"']+)[\"']>([\s\S]*?)</template>"#
        guard let regex = try? NSRegularExpression(pattern: templatePattern) else {
            return templates
        }
        
        let range = NSRange(wxml.startIndex..., in: wxml)
        let matches = regex.matches(in: wxml, range: range)
        
        for match in matches {
            guard let nameRange = Range(match.range(at: 1), in: wxml),
                  let contentRange = Range(match.range(at: 2), in: wxml) else {
                continue
            }
            
            let name = String(wxml[nameRange])
            let content = String(wxml[contentRange])
            templates[name] = parse(content)
        }
        
        return templates
    }
    
    /// 提取插值表达式
    public func extractInterpolations(_ text: String) -> [String] {
        var expressions: [String] = []
        
        let pattern = #"\{\{([^}]+)\}\}"#
        guard let regex = try? NSRegularExpression(pattern: pattern) else {
            return expressions
        }
        
        let range = NSRange(text.startIndex..., in: text)
        let matches = regex.matches(in: text, range: range)
        
        for match in matches {
            guard let exprRange = Range(match.range(at: 1), in: text) else {
                continue
            }
            expressions.append(String(text[exprRange]))
        }
        
        return expressions
    }
    
    // MARK: - Private Parsing Methods
    
    private func parseNode() -> WxmlNode {
        skipWhitespaceAndComments()
        
        guard !isAtEnd else {
            return WxmlNode(element: "root")
        }
        
        if check(current: "<") {
            return parseElement()
        } else {
            return parseText()
        }
    }
    
    private func parseElement() -> WxmlNode {
        advance() // consume '<'
        
        let tagName = parseTagName()
        let node = WxmlNode(element: tagName)
        
        // 解析属性
        while !isAtEnd && !check(current: ">") && !check(current: "/") {
            skipWhitespace()
            
            if check(current: ">") || check(current: "/") {
                break
            }
            
            let attr = parseAttribute()
            node.attributes[attr.name] = attr.value
        }
        
        // 自闭合标签
        if check(current: "/") {
            advance()
            if check(current: ">") {
                advance()
                return node
            }
        }
        
        // 闭合标签
        if check(current: ">") {
            advance()
        }
        
        // 解析子节点
        if let _ = Self.voidElements[tagName] {
            return node
        }
        
        while !isAtEnd {
            skipWhitespaceAndComments()
            
            if checkPrefix("</") {
                advanceBy(2)
                skipTagName(tagName)
                skipWhitespace()
                if check(current: ">") {
                    advance()
                }
                break
            }
            
            let child = parseNode()
            if child.type != .element("root") {
                node.children.append(child)
            }
            
            // 检查是否是文本或插值
            if case .text = child.type { continue }
            if case .interpolation = child.type { continue }
            
            // 检查标签是否闭合
            if checkPrefix("</") {
                break
            }
        }
        
        return node
    }
    
    private func parseText() -> WxmlNode {
        var text = ""
        
        while !isAtEnd && !check(current: "<") {
            // 检查插值表达式
            if checkPrefix("{{") {
                advanceBy(2)
                let expr = parseUntil("}}")
                if checkPrefix("}}") {
                    advanceBy(2)
                }
                
                // 如果有累积文本，先创建文本节点
                if !text.isEmpty {
                    let textNode = WxmlNode(text: text)
                    text = ""
                    return textNode
                }
                
                return WxmlNode(interpolation: expr)
            }
            
            text.append(currentChar())
            advance()
        }
        
        return WxmlNode(text: text)
    }
    
    private func parseTagName() -> String {
        var name = ""
        
        while !isAtEnd && !isWhitespace(currentChar()) && !check(current: ">") && !check(current: "/") {
            name.append(currentChar())
            advance()
        }
        
        return name
    }
    
    private func skipTagName(_ expected: String) {
        let expectedChars = Array(expected)
        for char in expectedChars {
            if !isAtEnd && currentChar() == char {
                advance()
            }
        }
    }
    
    private func parseAttribute() -> (name: String, value: String) {
        var name = ""
        var value = ""
        
        // 解析属性名
        while !isAtEnd && !isWhitespace(currentChar()) && !check(current: "=") && !check(current: ">") && !check(current: "/") {
            name.append(currentChar())
            advance()
        }
        
        skipWhitespace()
        
        // 解析等号
        if check(current: "=") {
            advance()
            skipWhitespace()
            
            // 解析属性值
            let quote = currentChar()
            if quote == "\"" || quote == "'" {
                advance()
                while !isAtEnd && currentChar() != quote {
                    value.append(currentChar())
                    advance()
                }
                if !isAtEnd {
                    advance() // consume closing quote
                }
            } else {
                while !isAtEnd && !isWhitespace(currentChar()) && !check(current: ">") && !check(current: "/") {
                    value.append(currentChar())
                    advance()
                }
            }
        }
        
        return (name.trimmingCharacters(in: .whitespaces), value.trimmingCharacters(in: .whitespaces))
    }
    
    private func parseUntil(_ delimiter: String) -> String {
        var result = ""
        let delimiterChars = Array(delimiter)
        
        while !isAtEnd {
            var matched = true
            for (i, char) in delimiterChars.enumerated() {
                let index = input.index(currentIndex, offsetBy: i, limitedBy: input.endIndex)
                if let idx = index, idx < input.endIndex && input[idx] != char {
                    matched = false
                    break
                }
            }
            
            if matched {
                break
            }
            
            result.append(currentChar())
            advance()
        }
        
        return result
    }
    
    // MARK: - Helper Methods
    
    private var isAtEnd: Bool {
        return currentIndex >= input.endIndex
    }
    
    private func currentChar() -> Character {
        guard !isAtEnd else { return "\0" }
        return input[currentIndex]
    }
    
    private func check(current: Character) -> Bool {
        guard !isAtEnd else { return false }
        return input[currentIndex] == current
    }
    
    private func checkPrefix(_ prefix: String) -> Bool {
        let chars = Array(prefix)
        for (i, char) in chars.enumerated() {
            let index = input.index(currentIndex, offsetBy: i, limitedBy: input.endIndex)
            if let idx = index, idx < input.endIndex && input[idx] != char {
                return false
            }
        }
        return true
    }
    
    private func advance() {
        guard !isAtEnd else { return }
        currentIndex = input.index(after: currentIndex)
        if currentChar() == "\n" {
            line += 1
            column = 1
        } else {
            column += 1
        }
    }
    
    private func advanceBy(_ count: Int) {
        for _ in 0..<count {
            advance()
        }
    }
    
    private func skipWhitespace() {
        while !isAtEnd && isWhitespace(currentChar()) {
            advance()
        }
    }
    
    private func skipWhitespaceAndComments() {
        while !isAtEnd {
            skipWhitespace()
            
            if checkPrefix("<!--") {
                advanceBy(4)
                while !isAtEnd && !checkPrefix("-->") {
                    advance()
                }
                if checkPrefix("-->") {
                    advanceBy(3)
                }
            } else {
                break
            }
        }
    }
    
    private func isWhitespace(_ char: Character) -> Bool {
        return char == " " || char == "\n" || char == "\r" || char == "\t"
    }
    
    private static let voidElements: Set<String> = [
        "area", "base", "br", "col", "embed", "hr", "img", "input",
        "link", "meta", "param", "source", "track", "wbr"
    ]
}

/// WXML 序列化器
extension WxmlNode {
    
    /// 转换为 JSON 描述
    public func toJSON() -> [String: Any] {
        var json: [String: Any] = [:]
        
        switch type {
        case .element(let tag):
            json["tag"] = tag
            json["type"] = "element"
        case .text(let content):
            json["content"] = content
            json["type"] = "text"
        case .interpolation(let expr):
            json["expression"] = expr
            json["type"] = "interpolation"
        }
        
        json["attributes"] = attributes
        json["children"] = children.map { $0.toJSON() }
        
        return json
    }
}
