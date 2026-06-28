import Foundation

/// 事件桥接器 - 处理小程序与Native之间的事件通信
final class EventBridge {
    
    /// 事件监听器注册表
    private var eventListeners: [String: [EventListener]] = [:]
    
    /// 事件调度队列
    private let eventQueue = DispatchQueue(label: "com.microapp.eventbridge", qos: .userInteractive)
    
    /// 事件ID生成器
    private var eventIdGenerator: Int = 0
    
    init() {
        Logger.log("EventBridge initialized", level: .debug)
    }
    
    // MARK: - 事件监听
    
    /// 监听事件
    func on(eventName: String, handler: @escaping EventHandler) -> String {
        let listenerId = generateListenerId()
        let listener = EventListener(id: listenerId, eventName: eventName, handler: handler)
        
        if eventListeners[eventName] == nil {
            eventListeners[eventName] = []
        }
        eventListeners[eventName]?.append(listener)
        
        Logger.log("EventBridge listener added: \(eventName), id: \(listenerId)", level: .debug)
        return listenerId
    }
    
    /// 单次监听事件
    func once(eventName: String, handler: @escaping EventHandler) -> String {
        let listenerId = generateListenerId()
        let listener = EventListener(id: listenerId, eventName: eventName, handler: handler, once: true)
        
        if eventListeners[eventName] == nil {
            eventListeners[eventName] = []
        }
        eventListeners[eventName]?.append(listener)
        
        Logger.log("EventBridge once listener added: \(eventName), id: \(listenerId)", level: .debug)
        return listenerId
    }
    
    /// 取消监听
    func off(eventName: String, listenerId: String? = nil) {
        if let listenerId = listenerId {
            // 移除指定监听器
            eventListeners[eventName]?.removeAll { $0.id == listenerId }
            Logger.log("EventBridge listener removed: \(eventName), id: \(listenerId)", level: .debug)
        } else {
            // 移除所有该事件的监听器
            eventListeners[eventName]?.removeAll()
            Logger.log("EventBridge all listeners removed: \(eventName)", level: .debug)
        }
    }
    
    /// 取消所有监听
    func offAll() {
        eventListeners.removeAll()
        Logger.log("EventBridge all listeners removed", level: .debug)
    }
    
    // MARK: - 事件触发
    
    /// 触发事件
    func emit(eventName: String, data: [String: Any]?) {
        eventQueue.async { [weak self] in
            self?.processEvent(eventName: eventName, data: data)
        }
    }
    
    /// 同步触发事件
    func emitSync(eventName: String, data: [String: Any]?) {
        processEvent(eventName: eventName, data: data)
    }
    
    /// 处理事件
    private func processEvent(eventName: String, data: [String: Any]?) {
        guard let listeners = eventListeners[eventName] else {
            Logger.log("EventBridge no listeners for event: \(eventName)", level: .debug)
            return
        }
        
        let event = AppletEvent(
            id: generateEventId(),
            name: eventName,
            data: data ?? [:],
            timestamp: Date()
        )
        
        // 复制一份监听器列表，防止监听器在执行过程中被修改
        let listenersCopy = listeners
        
        for listener in listenersCopy {
            listener.handler(event)
            
            // 如果是一次性监听器，触发后移除
            if listener.once {
                eventListeners[eventName]?.removeAll { $0.id == listener.id }
            }
        }
        
        Logger.log("EventBridge event processed: \(eventName), listeners: \(listenersCopy.count)", level: .debug)
    }
    
    // MARK: - 页面事件
    
    /// 页面加载完成
    func pageOnLoad(query: [String: String]?) {
        emit(eventName: "page.onLoad", data: ["query": query ?? [:]])
    }
    
    /// 页面显示
    func pageOnShow() {
        emit(eventName: "page.onShow", data: nil)
    }
    
    /// 页面隐藏
    func pageOnHide() {
        emit(eventName: "page.onHide", data: nil)
    }
    
    /// 页面卸载
    func pageOnUnload() {
        emit(eventName: "page.onUnload", data: nil)
    }
    
    /// 页面滚动
    func pageOnScroll(offset: CGFloat) {
        emit(eventName: "page.onScroll", data: ["scrollTop": offset])
    }
    
    /// 下拉刷新
    func pageOnPullDownRefresh() {
        emit(eventName: "page.onPullDownRefresh", data: nil)
    }
    
    /// 上拉触底
    func pageOnReachBottom() {
        emit(eventName: "page.onReachBottom", data: nil)
    }
    
    /// 页面尺寸改变
    func pageOnResize(size: CGSize) {
        emit(eventName: "page.onResize", data: ["width": size.width, "height": size.height])
    }
    
    // MARK: - 应用事件
    
    /// 应用启动
    func appOnLaunch(query: [String: String]?, scene: Int?) {
        emit(eventName: "app.onLaunch", data: [
            "query": query ?? [:],
            "scene": scene ?? 0
        ])
    }
    
    /// 应用显示
    func appOnShow(query: [String: String]?, scene: Int?) {
        emit(eventName: "app.onShow", data: [
            "query": query ?? [:],
            "scene": scene ?? 0
        ])
    }
    
    /// 应用隐藏
    func appOnHide() {
        emit(eventName: "app.onHide", data: nil)
    }
    
    // MARK: - 组件事件
    
    /// 组件事件
    func componentOnTap(componentId: String, eventName: String, data: [String: Any]?) {
        emit(eventName: "component.\(eventName)", data: [
            "componentId": componentId,
            "data": data ?? [:]
        ])
    }
    
    /// 组件触摸开始
    func componentOnTouchStart(componentId: String, touches: [CGPoint]) {
        emit(eventName: "component.onTouchStart", data: [
            "componentId": componentId,
            "touches": touches.map { ["x": $0.x, "y": $0.y] }
        ])
    }
    
    /// 组件触摸移动
    func componentOnTouchMove(componentId: String, touches: [CGPoint]) {
        emit(eventName: "component.onTouchMove", data: [
            "componentId": componentId,
            "touches": touches.map { ["x": $0.x, "y": $0.y] }
        ])
    }
    
    /// 组件触摸结束
    func componentOnTouchEnd(componentId: String, touches: [CGPoint]) {
        emit(eventName: "component.onTouchEnd", data: [
            "componentId": componentId,
            "touches": touches.map { ["x": $0.x, "y": $0.y] }
        ])
    }
    
    // MARK: - 私有方法
    
    /// 生成监听器ID
    private func generateListenerId() -> String {
        eventIdGenerator += 1
        return "listener_\(eventIdGenerator)"
    }
    
    /// 生成事件ID
    private func generateEventId() -> String {
        eventIdGenerator += 1
        return "event_\(eventIdGenerator)"
    }
    
    /// 获取监听器数量
    func getListenerCount(eventName: String) -> Int {
        return eventListeners[eventName]?.count ?? 0
    }
    
    /// 获取所有事件名称
    func getAllEventNames() -> [String] {
        return Array(eventListeners.keys)
    }
}

// MARK: - Supporting Types

/// 事件监听器
struct EventListener {
    let id: String
    let eventName: String
    let handler: EventHandler
    let once: Bool
    
    init(id: String, eventName: String, handler: @escaping EventHandler, once: Bool = false) {
        self.id = id
        self.eventName = eventName
        self.handler = handler
        self.once = once
    }
}

/// 事件处理器
typealias EventHandler = (AppletEvent) -> Void

/// 小程序事件
struct AppletEvent {
    let id: String
    let name: String
    let data: [String: Any]
    let timestamp: Date
    
    /// 获取字符串数据
    func string(forKey key: String) -> String? {
        return data[key] as? String
    }
    
    /// 获取字典数据
    func dictionary(forKey key: String) -> [String: Any]? {
        return data[key] as? [String: Any]
    }
    
    /// 获取数组数据
    func array(forKey key: String) -> [Any]? {
        return data[key] as? [Any]
    }
    
    /// 获取数字数据
    func number(forKey key: String) -> NSNumber? {
        return data[key] as? NSNumber
    }
}
