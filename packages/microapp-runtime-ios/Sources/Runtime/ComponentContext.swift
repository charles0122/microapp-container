import Foundation
import UIKit

/// 组件上下文
public class ComponentContext {
    public let componentId: String
    public var data: [String: Any]
    public var properties: [String: Any]
    public var methods: [String: Any]
    
    private weak var pageContext: PageContext?
    
    public init(componentId: String, pageContext: PageContext) {
        self.componentId = componentId
        self.data = [:]
        self.properties = [:]
        self.methods = [:]
        self.pageContext = pageContext
    }
    
    /// 设置属性
    public func setProperty(_ key: String, value: Any) {
        properties[key] = value
    }
    
    /// 获取属性
    public func getProperty(_ key: String) -> Any? {
        return properties[key]
    }
    
    /// 注册方法
    public func registerMethod(_ name: String, handler: @escaping (Any?) -> Any?) {
        methods[name] = handler
    }
    
    /// 调用方法
    public func callMethod(_ name: String, args: Any?) -> Any? {
        guard let handler = methods[name] as? (Any?) -> Any? else {
            return nil
        }
        return handler(args)
    }
    
    /// 触发事件
    public func triggerEvent(_ eventName: String, detail: [String: Any] = [:]) {
        // 触发组件事件
        NotificationCenter.default.post(
            name: .mpComponentEvent,
            object: nil,
            userInfo: [
                "componentId": componentId,
                "event": eventName,
                "detail": detail
            ]
        )
    }
    
    /// 获取页面上下文
    public func getPageContext() -> PageContext? {
        return pageContext
    }
    
    /// 创建节点选择器
    public func createSelectorQuery() -> MpSelectorQuery {
        return MpSelectorQuery(pageContext: pageContext)
    }
}

/// 节点选择查询
public class MpSelectorQuery {
    private weak var pageContext: PageContext?
    private var selectors: [String] = []
    
    public init(pageContext: PageContext?) {
        self.pageContext = pageContext
    }
    
    /// 选择节点
    public func select(_ selector: String) -> MpSelectorQuery {
        selectors.append(selector)
        return self
    }
    
    /// 选择所有节点
    public func selectAll(_ selector: String) -> MpSelectorQuery {
        selectors.append(selector)
        return self
    }
    
    /// 获取节点信息
    public func boundingClientRect(_ callback: @escaping ([MpRectInfo]) -> Void) {
        // 实现获取节点布局信息
        var rects: [MpRectInfo] = []
        callback(rects)
    }
    
    /// 获取滚动位置
    public func scrollOffset(_ callback: @escaping ([MpScrollInfo]) -> Void) {
        // 实现获取滚动位置
        var offsets: [MpScrollInfo] = []
        callback(offsets)
    }
    
    /// 获取节点信息
    public func fields(_ fields: [String: Any], callback: @escaping ([String: Any]) -> Void) {
        // 实现获取节点字段信息
        var info: [String: Any] = [:]
        callback(info)
    }
    
    /// 执行查询
    public func exec(_ callback: @escaping ([[String: Any]]) -> Void) {
        // 执行所有查询
        var results: [[String: Any]] = []
        callback(results)
    }
}

/// 节点布局信息
public struct MpRectInfo {
    public let id: String
    public let left: CGFloat
    public let top: CGFloat
    public let right: CGFloat
    public let bottom: CGFloat
    public let width: CGFloat
    public let height: CGFloat
}

/// 滚动信息
public struct MpScrollInfo {
    public let id: String
    public let scrollLeft: CGFloat
    public let scrollTop: CGFloat
}

/// 组件事件通知
extension Notification.Name {
    public static let mpComponentEvent = Notification.Name("MpComponentEvent")
}
