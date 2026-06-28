import Foundation

/// JS 引擎协议
public protocol JSEngine {
    /// 初始化引擎
    func initialize()
    
    /// 执行脚本
    func execute(_ script: String, completion: ((Result<Any?, Error>) -> Void)?)
    
    /// 调用方法
    func callMethod(_ name: String, args: [Any], completion: ((Result<Any?, Error>) -> Void)?)
    
    /// 设置全局对象
    func setGlobalObject(_ object: [String: Any])
    
    /// 获取全局对象
    func getGlobalObject(_ name: String) -> Any?
    
    /// 加载模块
    func loadModule(_ moduleName: String, completion: ((Result<Any?, Error>) -> Void)?)
    
    /// 销毁引擎
    func destroy()
}

/// JS 引擎错误
public enum JSEngineError: Error {
    case initializationFailed
    case executionFailed(String)
    case methodNotFound(String)
    case timeout
    case invalidArguments
}

/// JavaScriptCore JS 引擎实现
public class JavaScriptCoreEngine: JSEngine {
    
    private var context: JSContext?
    private let lock = NSLock()
    private var isReady = false
    
    public init() {}
    
    public func initialize() {
        lock.lock()
        defer { lock.unlock() }
        
        context = JSContext()
        
        guard let ctx = context else {
            return
        }
        
        // 设置异常处理
        ctx.exceptionHandler = { _, exception in
            print("JS Exception: \(exception?.toString() ?? "unknown")")
        }
        
        // 设置全局变量
        ctx.globalObject.setValue(NSNumber(value: true), forProperty: "__IOS__")
        ctx.globalObject.setValue(NSNumber(value: false), forProperty: "__ANDROID__")
        
        // 设置 console
        let consoleLog: @convention(block) (String) -> Void = { message in
            print("JS Console: \(message)")
        }
        ctx.globalObject.setValue(unsafeBitCast(consoleLog, to: AnyObject.self), forProperty: "console")
        
        // 设置 setTimeout
        let setTimeout: @convention(block) (JSValue, Double) -> Void = { callback, delay in
            DispatchQueue.main.asyncAfter(deadline: .now() + delay / 1000.0) {
                callback.call(withArguments: [])
            }
        }
        ctx.globalObject.setValue(unsafeBitCast(setTimeout, to: AnyObject.self), forProperty: "setTimeout")
        
        // 设置 setInterval
        let setInterval: @convention(block) (JSValue, Double) -> Void = { callback, interval in
            // 返回 timer ID，实际实现需要管理 timer
            DispatchQueue.main.async {
                callback.call(withArguments: [])
            }
        }
        ctx.globalObject.setValue(unsafeBitCast(setInterval, to: AnyObject.self), forProperty: "setInterval")
        
        // 设置 JSON
        let jsonStringify: @convention(block) (JSValue) -> String? = { value in
            if let dict = value.toDictionary() {
                if let data = try? JSONSerialization.data(withJSONObject: dict),
                   let str = String(data: data, encoding: .utf8) {
                    return str
                }
            }
            return nil
        }
        ctx.globalObject.setValue(unsafeBitCast(jsonStringify, to: AnyObject.self), forProperty: "JSON")
        
        isReady = true
    }
    
    public func execute(_ script: String, completion: ((Result<Any?, Error>) -> Void)?) {
        lock.lock()
        defer { lock.unlock() }
        
        guard isReady, let ctx = context else {
            completion?(.failure(JSEngineError.initializationFailed))
            return
        }
        
        DispatchQueue.global(qos: .userInitiated).async {
            do {
                let result = try ctx.evaluateScript(script)
                let value: Any?
                if result.isUndefined || result.isNull {
                    value = nil
                } else if result.isString {
                    value = result.toString()
                } else if result.isNumber {
                    value = result.toDouble()
                } else if result.isBoolean {
                    value = result.toBool()
                } else if result.isArray {
                    value = result.toArray()
                } else if result.isObject {
                    value = result.toDictionary()
                } else {
                    value = result.toString()
                }
                
                DispatchQueue.main.async {
                    completion?(.success(value))
                }
            } catch {
                DispatchQueue.main.async {
                    completion?(.failure(JSEngineError.executionFailed(error.localizedDescription)))
                }
            }
        }
    }
    
    public func callMethod(_ name: String, args: [Any], completion: ((Result<Any?, Error>) -> Void)?) {
        lock.lock()
        defer { lock.unlock() }
        
        guard isReady, let ctx = context else {
            completion?(.failure(JSEngineError.initializationFailed))
            return
        }
        
        guard let method = ctx.globalObject.value(forProperty: name) else {
            completion?(.failure(JSEngineError.methodNotFound(name)))
            return
        }
        
        let jsArgs = args.map { arg -> AnyObject in
            if let dict = arg as? [String: Any] {
                return dict as NSDictionary as AnyObject
            } else if let array = arg as? [Any] {
                return array as NSArray as AnyObject
            } else if let str = arg as? String {
                return str as AnyObject
            } else if let num = arg as? NSNumber {
                return num
            } else {
                return "\(arg)" as AnyObject
            }
        }
        
        DispatchQueue.global(qos: .userInitiated).async {
            do {
                let result = try method.call(withArguments: jsArgs)
                let value: Any?
                if result?.isUndefined == true || result?.isNull == true {
                    value = nil
                } else if let r = result {
                    value = r.toDictionary() ?? r.toString()
                } else {
                    value = nil
                }
                
                DispatchQueue.main.async {
                    completion?(.success(value))
                }
            } catch {
                DispatchQueue.main.async {
                    completion?(.failure(JSEngineError.executionFailed(error.localizedDescription)))
                }
            }
        }
    }
    
    public func setGlobalObject(_ object: [String: Any]) {
        lock.lock()
        defer { lock.unlock() }
        
        guard isReady, let ctx = context else { return }
        
        for (key, value) in object {
            ctx.globalObject.setValue(value as NSObject, forProperty: key)
        }
    }
    
    public func getGlobalObject(_ name: String) -> Any? {
        lock.lock()
        defer { lock.unlock() }
        
        guard isReady, let ctx = context else { return nil }
        
        return ctx.globalObject.value(forProperty: name)
    }
    
    public func loadModule(_ moduleName: String, completion: ((Result<Any?, Error>) -> Void)?) {
        // 实现模块加载
        let script = "require('\(moduleName)')"
        execute(script, completion: completion)
    }
    
    public func destroy() {
        lock.lock()
        defer { lock.unlock() }
        
        isReady = false
        context = nil
    }
}
