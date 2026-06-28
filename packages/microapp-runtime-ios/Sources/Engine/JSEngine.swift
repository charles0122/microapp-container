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
