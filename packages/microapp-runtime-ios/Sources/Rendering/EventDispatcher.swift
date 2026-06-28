import UIKit

/// 事件类型
public enum MpEventType: String {
    case tap = "tap"
    case longpress = "longpress"
    case touchstart = "touchstart"
    case touchmove = "touchmove"
    case touchend = "touchend"
    case touchcancel = "touchcancel"
    case input = "input"
    case change = "change"
    case focus = "focus"
    case blur = "blur"
    case confirm = "confirm"
    case scrolltoupper = "scrolltoupper"
    case scrolltolower = "scrolltolower"
    case reachbottom = "reachbottom"
    case pullrefresh = "pullrefresh"
}

/// 小程序事件
public class MpEvent {
    public let type: MpEventType
    public let target: EventTarget
    public let currentTarget: EventTarget
    public var detail: [String: Any]
    public var touches: [[String: Any]]
    public let timestamp: TimeInterval
    
    public init(type: MpEventType, target: EventTarget, currentTarget: EventTarget, 
                detail: [String: Any] = [:], touches: [[String: Any]] = [], 
                timestamp: TimeInterval = Date().timeIntervalSince1970) {
        self.type = type
        self.target = target
        self.currentTarget = currentTarget
        self.detail = detail
        self.touches = touches
        self.timestamp = timestamp
    }
}

/// 事件目标
public class EventTarget {
    public let id: String?
    public let tagName: String
    public let dataset: [String: Any]
    
    public init(id: String?, tagName: String, dataset: [String: Any] = [:]) {
        self.id = id
        self.tagName = tagName
        self.dataset = dataset
    }
}

/// 事件分发器
public class EventDispatcher {
    public weak var context: PageContext?
    
    private var eventBindings: [String: [String]] = [:] // viewId -> [handlerNames]
    
    public init(context: PageContext) {
        self.context = context
    }
    
    /// 绑定事件
    public func bind(event: MpEventType, handler: String, viewId: String? = nil) {
        let key = viewId ?? "_global"
        if eventBindings[key] == nil {
            eventBindings[key] = []
        }
        eventBindings[key]?.append(handler)
    }
    
    /// 解绑事件
    public func unbind(event: MpEventType, handler: String? = nil, viewId: String? = nil) {
        let key = viewId ?? "_global"
        if let handler = handler {
            eventBindings[key]?.removeAll { $0 == handler }
        } else {
            eventBindings[key]?.removeAll()
        }
    }
    
    /// 触发事件
    public func dispatch(_ event: MpEvent, from view: UIView? = nil) {
        guard let context = context else { return }
        
        // 获取绑定的处理器
        let viewId = view?.mp_id ?? "_global"
        let handlers = eventBindings[viewId] ?? eventBindings["_global"] ?? []
        
        for handler in handlers {
            context.callMethod(handler, event: event)
        }
    }
    
    /// 处理点击事件
    public func handleTap(_ view: UIView, handler: String) {
        let target = EventTarget(
            id: view.mp_id,
            tagName: view.mp_tagName,
            dataset: view.mp_dataset
        )
        
        let event = MpEvent(
            type: .tap,
            target: target,
            currentTarget: target
        )
        
        dispatch(event, from: view)
        
        // 调用上下文中的方法
        context?.callMethod(handler, event: event)
    }
    
    /// 处理长按事件
    public func handleLongPress(_ view: UIView, handler: String) {
        let target = EventTarget(
            id: view.mp_id,
            tagName: view.mp_tagName,
            dataset: view.mp_dataset
        )
        
        let event = MpEvent(
            type: .longpress,
            target: target,
            currentTarget: target
        )
        
        context?.callMethod(handler, event: event)
    }
    
    /// 处理输入事件
    public func handleInput(_ textField: UITextField, handler: String) {
        let target = EventTarget(
            id: textField.mp_id,
            tagName: "input",
            dataset: textField.mp_dataset
        )
        
        let event = MpEvent(
            type: .input,
            target: target,
            currentTarget: target,
            detail: ["value": textField.text ?? ""]
        )
        
        context?.callMethod(handler, event: event)
    }
    
    /// 处理焦点事件
    public func handleFocus(_ view: UIView, handler: String) {
        let target = EventTarget(
            id: view.mp_id,
            tagName: view.mp_tagName,
            dataset: view.mp_dataset
        )
        
        let event = MpEvent(
            type: .focus,
            target: target,
            currentTarget: target
        )
        
        context?.callMethod(handler, event: event)
    }
    
    /// 处理失焦事件
    public func handleBlur(_ view: UIView, handler: String) {
        let target = EventTarget(
            id: view.mp_id,
            tagName: view.mp_tagName,
            dataset: view.mp_dataset
        )
        
        let event = MpEvent(
            type: .blur,
            target: target,
            currentTarget: target,
            detail: ["value": (view as? UITextField)?.text ?? ""]
        )
        
        context?.callMethod(handler, event: event)
    }
    
    /// 处理确认事件
    public func handleConfirm(_ textField: UITextField, handler: String) {
        let target = EventTarget(
            id: textField.mp_id,
            tagName: "input",
            dataset: textField.mp_dataset
        )
        
        let event = MpEvent(
            type: .confirm,
            target: target,
            currentTarget: target,
            detail: ["value": textField.text ?? ""]
        )
        
        context?.callMethod(handler, event: event)
    }
    
    /// 处理滚动事件
    public func handleScroll(_ scrollView: UIScrollView, handler: String, scrollType: String) {
        let target = EventTarget(
            id: scrollView.mp_id,
            tagName: "scroll-view",
            dataset: scrollView.mp_dataset
        )
        
        var detail: [String: Any] = [
            "scrollLeft": scrollView.contentOffset.x,
            "scrollTop": scrollView.contentOffset.y
        ]
        
        if scrollType == "upper" {
            detail["direction"] = "top"
        } else if scrollType == "lower" {
            detail["direction"] = "bottom"
        }
        
        let event = MpEvent(
            type: scrollType == "upper" ? .scrolltoupper : .scrolltolower,
            target: target,
            currentTarget: target,
            detail: detail
        )
        
        context?.callMethod(handler, event: event)
    }
    
    /// 处理下拉刷新
    public func handlePullRefresh(_ scrollView: UIScrollView, handler: String) {
        let target = EventTarget(
            id: scrollView.mp_id,
            tagName: "scroll-view",
            dataset: scrollView.mp_dataset
        )
        
        let event = MpEvent(
            type: .pullrefresh,
            target: target,
            currentTarget: target
        )
        
        context?.callMethod(handler, event: event)
    }
    
    /// 处理触摸事件
    public func handleTouch(_ view: UIView, event: MpEventType, touches: Set<UITouch>) {
        let target = EventTarget(
            id: view.mp_id,
            tagName: view.mp_tagName,
            dataset: view.mp_dataset
        )
        
        var touchArray: [[String: Any]] = []
        for touch in touches {
            touchArray.append([
                "x": touch.location(in: view).x,
                "y": touch.location(in: view).y,
                "identifier": touch.hash
            ])
        }
        
        let mpEvent = MpEvent(
            type: event,
            target: target,
            currentTarget: target,
            touches: touchArray
        )
        
        dispatch(mpEvent, from: view)
    }
}

/// UIView 事件扩展
extension UIView {
    
    private static var idKey: UInt8 = 0
    private static var tagNameKey: UInt8 = 0
    private static var datasetKey: UInt8 = 0
    private static var eventDispatcherKey: UInt8 = 0
    
    /// 视图 ID
    public var mp_id: String? {
        get { objc_getAssociatedObject(self, &UIView.idKey) as? String }
        set { objc_setAssociatedObject(self, &UIView.idKey, newValue, .OBJC_ASSOCIATION_RETAIN_NONATOMIC) }
    }
    
    /// 标签名
    public var mp_tagName: String {
        get { objc_getAssociatedObject(self, &UIView.tagNameKey) as? String ?? "view" }
        set { objc_setAssociatedObject(self, &UIView.tagNameKey, newValue, .OBJC_ASSOCIATION_RETAIN_NONATOMIC) }
    }
    
    /// 数据集
    public var mp_dataset: [String: Any] {
        get { objc_getAssociatedObject(self, &UIView.datasetKey) as? [String: Any] ?? [:] }
        set { objc_setAssociatedObject(self, &UIView.datasetKey, newValue, .OBJC_ASSOCIATION_RETAIN_NONATOMIC) }
    }
    
    /// 事件分发器
    var mp_eventDispatcher: EventDispatcher? {
        get { objc_getAssociatedObject(self, &UIView.eventDispatcherKey) as? EventDispatcher }
        set { objc_setAssociatedObject(self, &UIView.eventDispatcherKey, newValue, .OBJC_ASSOCIATION_RETAIN_NONATOMIC) }
    }
}

/// 触摸事件拦截器
class MpTouchEventInterceptor: UIView {
    weak var eventDispatcher: EventDispatcher?
    weak var targetView: UIView?
    var gestureHandler: String?
    
    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        if let handler = gestureHandler, let dispatcher = eventDispatcher, let view = targetView {
            dispatcher.handleTouch(view, event: .touchstart, touches: touches)
        }
        super.touchesBegan(touches, with: event)
    }
    
    override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) {
        if let handler = gestureHandler, let dispatcher = eventDispatcher, let view = targetView {
            dispatcher.handleTouch(view, event: .touchmove, touches: touches)
        }
        super.touchesMoved(touches, with: event)
    }
    
    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        if let handler = gestureHandler, let dispatcher = eventDispatcher, let view = targetView {
            dispatcher.handleTouch(view, event: .touchend, touches: touches)
        }
        super.touchesEnded(touches, with: event)
    }
    
    override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent?) {
        if let handler = gestureHandler, let dispatcher = eventDispatcher, let view = targetView {
            dispatcher.handleTouch(view, event: .touchcancel, touches: touches)
        }
        super.touchesCancelled(touches, with: event)
    }
}
