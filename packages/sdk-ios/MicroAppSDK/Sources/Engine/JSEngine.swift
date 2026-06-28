import Foundation

/// JS引擎协议
protocol JSEngineProtocol {
    func execute()
    func evaluateScript(_ script: String)
    func reset()
    func callMethod(_ methodName: String, arguments: [Any]?) -> Any?
}

/// JS引擎实现
final class JSEngine: JSEngineProtocol {
    
    /// JS上下文状态
    enum State {
        case idle
        case ready
        case executing
        case error
    }
    
    /// 当前状态
    private(set) var state: State = .idle
    
    /// 执行的脚本内容
    private var scriptContent: String = ""
    
    /// 脚本路径
    private var scriptPath: URL?
    
    /// 全局对象池
    private var globalObjects: [String: Any] = [:]
    
    /// 方法注册表
    private var registeredMethods: [String: (([Any]?) -> Any?)] = [:]
    
    /// 回调处理器
    private var callbackHandlers: [String: (Any?) -> Void] = [:]
    
    init() {
        state = .ready
        Logger.log("JSEngine initialized", level: .debug)
    }
    
    /// 执行脚本
    func execute() {
        guard state == .ready else { return }
        
        state = .executing
        
        // 加载脚本内容
        loadScript()
        
        // 执行脚本
        performExecution()
        
        state = .ready
    }
    
    /// 加载脚本
    private func loadScript() {
        // 这里可以集成 JavaScriptCore 框架或 WebView 进行脚本执行
        // 为了保持独立性，这里使用模拟实现
        Logger.log("JSEngine loading script", level: .debug)
    }
    
    /// 执行脚本
    private func performExecution() {
        Logger.log("JSEngine executing script", level: .debug)
        
        // 模拟JS执行
        // 实际实现中会使用 JavaScriptCore 框架
    }
    
    /// 执行特定脚本
    func evaluateScript(_ script: String) {
        guard state == .ready || state == .executing else { return }
        
        Logger.log("JSEngine evaluating script: \(script.prefix(100))...", level: .debug)
        
        // 模拟脚本评估
        // 实际实现中使用 JSContext.evaluateScript()
    }
    
    /// 重置引擎
    func reset() {
        state = .idle
        scriptContent = ""
        scriptPath = nil
        globalObjects.removeAll()
        registeredMethods.removeAll()
        callbackHandlers.removeAll()
        
        Logger.log("JSEngine reset", level: .debug)
    }
    
    /// 调用JS方法
    func callMethod(_ methodName: String, arguments: [Any]?) -> Any? {
        guard state == .ready else {
            Logger.log("JSEngine not ready for method call: \(methodName)", level: .error)
            return nil
        }
        
        Logger.log("JSEngine calling method: \(methodName)", level: .debug)
        
        // 检查是否有注册的方法
        if let handler = registeredMethods[methodName] {
            return handler(arguments)
        }
        
        // 模拟方法调用
        return simulateMethodCall(methodName, arguments: arguments)
    }
    
    /// 注册方法
    func registerMethod(_ name: String, handler: @escaping ([Any]?) -> Any?) {
        registeredMethods[name] = handler
        Logger.log("JSEngine registered method: \(name)", level: .debug)
    }
    
    /// 注册回调
    func registerCallback(_ callbackId: String, handler: @escaping (Any?) -> Void) {
        callbackHandlers[callbackId] = handler
    }
    
    /// 触发回调
    func invokeCallback(_ callbackId: String, result: Any?) {
        callbackHandlers[callbackId]?(result)
        callbackHandlers.removeValue(forKey: callbackId)
    }
    
    /// 模拟方法调用（实际实现中会调用JS）
    private func simulateMethodCall(_ methodName: String, arguments: [Any]?) -> Any? {
        switch methodName {
        case "console.log":
            if let args = arguments, let first = args.first {
                Logger.log("JS: \(first)", level: .debug)
            }
            return nil
        case "setTimeout", "setInterval":
            return Int.random(in: 1000...9999)
        default:
            return nil
        }
    }
    
    /// 设置脚本路径
    func setScriptPath(_ path: URL) {
        self.scriptPath = path
    }
    
    /// 获取全局对象
    func getGlobalObject(_ key: String) -> Any? {
        return globalObjects[key]
    }
    
    /// 设置全局对象
    func setGlobalObject(_ value: Any?, forKey key: String) {
        globalObjects[key] = value
    }
}
