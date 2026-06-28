import Foundation

/// SDK 配置类
public final class SDKConfig {
    
    /// 应用ID
    public private(set) var appId: String = ""
    
    /// 应用密钥
    public private(set) var appSecret: String = ""
    
    /// 服务器地址
    public private(set) var serverUrl: String = ""
    
    /// 调试模式
    public var debug: Bool = false
    
    /// 日志级别
    public enum LogLevel: Int {
        case debug = 0
        case info = 1
        case warning = 2
        case error = 3
        case none = 4
    }
    
    /// 当前日志级别
    public var logLevel: LogLevel = .debug
    
    /// 预加载小程序列表
    public var preloadedApplets: [String] = []
    
    /// 缓存大小限制（字节）
    public var cacheSizeLimit: Int = 100 * 1024 * 1024 // 100MB
    
    /// 单次网络请求超时时间（秒）
    public var requestTimeout: TimeInterval = 30.0
    
    /// 小程序包下载目录
    public var downloadDirectory: URL?
    
    /// 是否启用 H5 混合渲染
    public var enableHybridRendering: Bool = true
    
    /// 是否启用性能追踪
    public var enablePerformanceTracking: Bool = true
    
    /// 用户自定义配置
    private var customConfigs: [String: Any] = [:]
    
    public init() {
        let cacheDir = FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask).first
        self.downloadDirectory = cacheDir?.appendingPathComponent("MicroAppSDK/Packages")
    }
    
    /// 更新配置
    public func update(appId: String, appSecret: String, serverUrl: String, debug: Bool = false) {
        self.appId = appId
        self.appSecret = appSecret
        self.serverUrl = serverUrl
        self.debug = debug
        self.logLevel = debug ? .debug : .warning
    }
    
    /// 设置自定义配置
    public func setCustomConfig(_ value: Any, forKey key: String) {
        customConfigs[key] = value
    }
    
    /// 获取自定义配置
    public func getCustomConfig<T>(forKey key: String) -> T? {
        return customConfigs[key] as? T
    }
    
    /// 重置配置
    public func reset() {
        appId = ""
        appSecret = ""
        serverUrl = ""
        debug = false
        logLevel = .debug
        preloadedApplets = []
        customConfigs = [:]
    }
}
