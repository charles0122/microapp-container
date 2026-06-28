import Foundation
import UIKit

/// 页面上下文
public class PageContext {
    public let pagePath: String
    public var data: [String: Any]
    public var pageStyles: [String: [String: Any]]
    public var eventHandlers: [String: String]
    public var wxml: String
    public var wxss: String
    public var js: String
    
    public var templates: [String: WxmlNode] = [:]
    
    private let dataBinding: DataBinding
    private var eventDispatcher: EventDispatcher
    
    private var jsEngine: JSEngine?
    
    public init(pagePath: String) {
        self.pagePath = pagePath
        self.data = [:]
        self.pageStyles = [:]
        self.eventHandlers = [:]
        self.wxml = ""
        self.wxss = ""
        self.js = ""
        
        self.dataBinding = DataBinding()
        self.eventDispatcher = EventDispatcher(context: self)
        self.dataBinding.context = self
        
        AppContext.shared.registerPageContext(pagePath, context: self)
    }
    
    /// 设置 JS 引擎
    public func setJSEngine(_ engine: JSEngine) {
        self.jsEngine = engine
    }
    
    /// 设置数据
    public func setData(_ newData: [String: Any]) {
        data.merge(newData) { _, new in new }
        // 触发 UI 更新
        NotificationCenter.default.post(name: .mpDataChanged, object: self)
    }
    
    /// 调用方法
    public func callMethod(_ name: String, args: [String: Any] = [:], event: MpEvent? = nil) {
        // 如果方法名包含冒号，说明是导航方法
        if name.contains(":") {
            let parts = name.split(separator: ":")
            if parts.count == 2 {
                let method = String(parts[0])
                let param = String(parts[1])
                
                switch method {
                case "navigateTo":
                    MicroAppRuntime.shared.navigateTo(pagePath: param, params: args)
                default:
                    break
                }
            }
            return
        }
        
        // 从 JS 运行时获取方法并调用
        guard let engine = jsEngine else { return }
        
        var jsArgs: [Any] = []
        if let event = event {
            jsArgs = [event.toDictionary()]
        } else if !args.isEmpty {
            jsArgs = [args]
        }
        
        engine.callMethod(name, args: jsArgs) { result in
            switch result {
            case .success:
                break
            case .failure(let error):
                print("JS Method Call Error: \(error)")
            }
        }
    }
    
    /// 评估表达式
    public func evaluateExpression(_ expression: String) -> Any? {
        return dataBinding.evaluate(expression)
    }
    
    /// 注册事件处理器
    public func registerEventHandler(event: String, handler: String) {
        eventHandlers[event] = handler
    }
    
    /// 加载 WXML
    public func loadWxml(_ wxml: String) {
        self.wxml = wxml
        let parser = WxmlParser()
        templates = parser.parseTemplates(wxml)
    }
    
    /// 加载 WXSS
    public func loadWxss(_ wxss: String) {
        self.wxss = wxss
        let styleParser = StyleParser()
        pageStyles = styleParser.parse(wxss)
    }
    
    /// 解析并渲染页面
    public func parseAndRender() -> UIView {
        let parser = WxmlParser()
        let ast = parser.parse(wxml)
        
        let vdom = buildVirtualDOM(ast)
        return renderVNode(vdom)
    }
    
    /// 构建虚拟 DOM
    private func buildVirtualDOM(_ node: WxmlNode) -> VNode {
        switch node.type {
        case .text(let content):
            return VNode(text: content)
            
        case .interpolation(let expr):
            let value = evaluateExpression(expr)
            return VNode(text: "\(value ?? "")")
            
        case .element(let tag):
            let vnode = VNode(tag: tag)
            vnode.attrs = node.attributes
            
            // 处理 wx:if
            if let wxIf = node.attributes["wx:if"] {
                let condition = evaluateExpression(wxIf) as? Bool ?? false
                if !condition {
                    return VNode(tag: "placeholder")
                }
            }
            
            // 处理 wx:elif
            if let wxElif = node.attributes["wx:elif"] {
                // 需要根据前一个条件判断
                // 简化实现
            }
            
            // 处理 wx:else
            if node.attributes["wx:else"] != nil {
                // 需要根据前一个条件判断
            }
            
            // 处理 wx:for
            if let wxFor = node.attributes["wx:for"] {
                let items = evaluateExpression(wxFor) as? [Any] ?? []
                let itemName = node.attributes["wx:for-item"] ?? "item"
                let indexName = node.attributes["wx:for-index"] ?? "index"
                
                var resultChildren: [VNode] = []
                for (index, item) in items.enumerated() {
                    var childContext = data
                    childContext[itemName] = item
                    childContext[indexName] = index
                    
                    // 保存当前上下文并设置循环上下文
                    let savedData = data
                    data.merge(childContext) { _, new in new }
                    
                    for child in node.children {
                        let childVNode = buildVirtualDOM(child)
                        resultChildren.append(childVNode)
                    }
                    
                    // 恢复上下文
                    data = savedData
                }
                vnode.children = resultChildren
            } else {
                // 递归处理子节点
                for child in node.children {
                    let childVNode = buildVirtualDOM(child)
                    vnode.children.append(childVNode)
                }
            }
            
            // 处理 wx:key
            if let wxKey = node.attributes["wx:key"] {
                vnode.key = wxKey
            }
            
            return vnode
        }
    }
    
    /// 渲染虚拟 DOM 节点为视图
    private func renderVNode(_ node: VNode) -> UIView {
        let mapper = ComponentMapperManager.shared.get(node.tag)
        return mapper?.mapToView(node, context: self) ?? UIView()
    }
    
    /// 执行页面 JS
    public func executePageJS() {
        guard let engine = jsEngine else { return }
        
        // 创建 Page 对象
        let pageScript = """
        Page({
            data: \(data.toJSONString() ?? "{}"),
            onLoad: function(options) {
                console.log('Page loaded', options);
            },
            onShow: function() {},
            onReady: function() {},
            onHide: function() {},
            onUnload: function() {},
            onPullDownRefresh: function() {},
            onReachBottom: function() {},
            onShareAppMessage: function() {},
            onPageScroll: function() {}
        });
        """
        
        engine.execute(pageScript) { result in
            switch result {
            case .success:
                break
            case .failure(let error):
                print("Page JS Execution Error: \(error)")
            }
        }
    }
}

// MARK: - MpEvent Extension

extension MpEvent {
    func toDictionary() -> [String: Any] {
        return [
            "type": type.rawValue,
            "target": [
                "id": target.id ?? "",
                "tagName": target.tagName,
                "dataset": target.dataset
            ],
            "currentTarget": [
                "id": currentTarget.id ?? "",
                "tagName": currentTarget.tagName,
                "dataset": currentTarget.dataset
            ],
            "detail": detail,
            "touches": touches,
            "timestamp": timestamp
        ]
    }
}

// MARK: - Dictionary Extension

extension Dictionary {
    func toJSONString() -> String? {
        guard let data = try? JSONSerialization.data(withJSONObject: self) else {
            return nil
        }
        return String(data: data, encoding: .utf8)
    }
}
