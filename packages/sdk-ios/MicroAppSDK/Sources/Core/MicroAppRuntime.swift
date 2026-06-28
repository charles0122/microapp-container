import Foundation

/// 小程序运行时
final class MicroAppRuntime {
    
    /// 运行时状态
    enum State {
        case idle
        case initializing
        case running
        case suspended
        case destroyed
    }
    
    /// 当前状态
    private(set) var state: State = .idle
    
    /// 关联的小程序ID
    private(set) var appletId: String?
    
    /// 关联的小程序版本
    private(set) var version: String?
    
    /// 启动参数
    private(set) var launchQuery: [String: String]?
    
    /// 启动场景值
    private(set) var scene: Int?
    
    /// 页面栈
    private(set) var pageStack: [String] = []
    
    /// 全局数据
    private(set) var globalData: [String: Any] = [:]
    
    /// 性能追踪器
    private let performanceTracker = PerformanceTracker()
    
    /// JS引擎
    private(set) var jsEngine: JSEngine?
    
    /// 渲染引擎
    private(set) var renderEngine: RenderEngine?
    
    /// API桥接器
    private(set) var apiBridge: APIBridge?
    
    /// 组件桥接器
    private(set) var componentBridge: ComponentBridge?
    
    /// 事件桥接器
    private(set) var eventBridge: EventBridge?
    
    init() {}
    
    /// 初始化运行时
    func initialize(appletId: String, version: String?, query: [String: String]?, scene: Int?) {
        self.appletId = appletId
        self.version = version ?? "1.0.0"
        self.launchQuery = query
        self.scene = scene
        self.state = .initializing
        
        setupEngines()
        
        Logger.log("MicroAppRuntime initialized for: \(appletId)", level: .info)
    }
    
    /// 配置引擎
    private func setupEngines() {
        jsEngine = JSEngine()
        renderEngine = RenderEngine()
        apiBridge = APIBridge()
        componentBridge = ComponentBridge()
        eventBridge = EventBridge()
    }
    
    /// 启动运行时
    func start() {
        guard state == .initializing else { return }
        
        state = .running
        
        // 通知JS引擎开始执行
        jsEngine?.execute()
        
        Logger.log("MicroAppRuntime started", level: .info)
    }
    
    /// 暂停运行时
    func suspend() {
        guard state == .running else { return }
        state = .suspended
        Logger.log("MicroAppRuntime suspended", level: .info)
    }
    
    /// 恢复运行时
    func resume() {
        guard state == .suspended else { return }
        state = .running
        Logger.log("MicroAppRuntime resumed", level: .info)
    }
    
    /// 销毁运行时
    func destroy() {
        state = .destroyed
        jsEngine = nil
        renderEngine = nil
        apiBridge = nil
        componentBridge = nil
        eventBridge = nil
        pageStack.removeAll()
        globalData.removeAll()
        Logger.log("MicroAppRuntime destroyed", level: .info)
    }
    
    /// 导航到页面
    func navigateTo(pagePath: String, query: [String: String]? = nil) {
        pageStack.append(pagePath)
        renderEngine?.navigateTo(pagePath: pagePath, query: query)
    }
    
    /// 返回页面
    @discardableResult
    func navigateBack(delta: Int = 1) -> Bool {
        guard pageStack.count > delta else { return false }
        for _ in 0..<delta {
            pageStack.removeLast()
        }
        let previousPage = pageStack.last
        renderEngine?.navigateBack(delta: delta)
        return previousPage != nil
    }
    
    /// 重定向到页面
    func redirectTo(pagePath: String, query: [String: String]? = nil) {
        if !pageStack.isEmpty {
            pageStack.removeLast()
        }
        pageStack.append(pagePath)
        renderEngine?.redirectTo(pagePath: pagePath, query: query)
    }
    
    /// 切换到Tab页面
    func switchTab(pagePath: String) {
        pageStack.removeAll()
        pageStack.append(pagePath)
        renderEngine?.switchTab(pagePath: pagePath)
    }
    
    /// 重新启动小程序
    func relaunch(pagePath: String, query: [String: String]? = nil) {
        pageStack.removeAll()
        pageStack.append(pagePath)
        state = .initializing
        jsEngine?.reset()
        renderEngine?.relaunch(pagePath: pagePath, query: query)
        start()
    }
    
    /// 设置全局数据
    func setGlobalData(_ data: [String: Any]) {
        globalData = data
    }
    
    /// 更新全局数据
    func updateGlobalData(_ data: [String: Any]) {
        globalData.merge(data) { _, new in new }
    }
    
    /// 获取性能数据
    func getPerformanceData() -> [String: Any] {
        return performanceTracker.getData()
    }
    
    /// 记录性能点
    func markPerformancePoint(_ name: String, duration: TimeInterval) {
        performanceTracker.markPoint(name, duration: duration)
    }
}
