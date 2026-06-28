import Foundation

/// MicroAppSDK 入口类
/// iOS小程序容器SDK单例，提供小程序运行能力的核心接口
public final class MicroAppSDK {
    
    /// 单例实例
    public static let shared = MicroAppSDK()
    
    /// SDK配置
    public private(set) var config: SDKConfig = SDKConfig()
    
    /// 是否已初始化
    public static var isInitialized: Bool {
        return shared._isInitialized
    }
    private var _isInitialized: Bool = false
    
    /// 当前运行的小程序信息
    public static var currentApplet: AppletInfo? {
        return shared._currentApplet
    }
    private var _currentApplet: AppletInfo?
    
    /// 当前运行时
    private var currentRuntime: MicroAppRuntime?
    
    /// 小程序管理器
    private let appletManager: AppletManager
    
    /// 包管理器
    private let packageManager: PackageManager
    
    /// 存储管理器
    private let storageManager: StorageManager
    
    /// 预加载的运行时缓存
    private var preloadedRuntimes: [String: MicroAppRuntime] = [:]
    
    /// 初始化锁
    private let initLock = NSLock()
    
    private init() {
        appletManager = AppletManager()
        packageManager = PackageManager()
        storageManager = StorageManager()
    }
    
    // MARK: - 初始化
    
    /// 初始化SDK
    /// - Parameters:
    ///   - appId: 应用ID
    ///   - appSecret: 应用密钥
    ///   - serverUrl: 服务器地址
    ///   - debug: 是否启用调试模式
    public static func initSDK(appId: String, appSecret: String, serverUrl: String, debug: Bool = false) {
        initLock.lock()
        defer { initLock.unlock() }
        
        let instance = shared
        instance.config.update(appId: appId, appSecret: appSecret, serverUrl: serverUrl, debug: debug)
        instance._isInitialized = true
        
        // 初始化日志系统
        Logger.enabled = debug
        Logger.logLevel = debug ? .debug : .warning
        
        // 创建下载目录
        if let downloadDir = instance.config.downloadDirectory {
            try? FileManager.default.createDirectory(at: downloadDir, withIntermediateDirectories: true)
        }
        
        Logger.log("MicroAppSDK initialized with appId: \(appId)", level: .info)
    }
    
    // MARK: - 小程序生命周期
    
    /// 启动小程序
    /// - Parameters:
    ///   - appletId: 小程序ID
    ///   - version: 指定版本，不指定则使用最新版本
    ///   - query: 启动参数
    ///   - scene: 启动场景值
    public static func launchApplet(appletId: String, version: String? = nil, query: [String: String]? = nil, scene: Int? = nil) {
        guard shared._isInitialized else {
            Logger.log("MicroAppSDK not initialized, call initSDK first", level: .error)
            return
        }
        
        Logger.log("Launching applet: \(appletId), version: \(version ?? "latest")", level: .info)
        
        // 获取小程序信息
        let appletInfo = shared.appletManager.getAppletInfo(appletId)
        
        // 检查是否需要下载包
        if let version = version ?? appletInfo?.version {
            if !shared.packageManager.isPackageDownloaded(appletId: appletId, version: version) {
                // 下载小程序包
                shared.downloadAndLaunch(appletId: appletId, version: version, query: query, scene: scene)
                return
            }
        } else {
            // 没有版本信息，需要先获取
            shared.fetchAndLaunch(appletId: appletId, query: query, scene: scene)
            return
        }
        
        // 执行启动
        shared.performLaunch(appletId: appletId, version: version, query: query, scene: scene)
    }
    
    /// 关闭小程序
    public static func closeApplet() {
        guard let runtime = shared.currentRuntime else {
            Logger.log("No applet is currently running", level: .warning)
            return
        }
        
        // 保存小程序数据
        if let appletId = runtime.appletId {
            shared.storageManager.syncToDisk(appletId: appletId)
        }
        
        // 销毁运行时
        runtime.destroy()
        shared.currentRuntime = nil
        shared._currentApplet = nil
        
        Logger.log("Applet closed", level: .info)
    }
    
    // MARK: - 预加载与缓存
    
    /// 预加载小程序
    /// - Parameters:
    ///   - appletId: 小程序ID
    ///   - version: 指定版本
    public static func preloadApplet(_ appletId: String, version: String? = nil) {
        guard shared._isInitialized else {
            Logger.log("MicroAppSDK not initialized", level: .error)
            return
        }
        
        Logger.log("Preloading applet: \(appletId)", level: .info)
        
        // 检查是否已缓存
        if shared.preloadedRuntimes[appletId] != nil {
            Logger.log("Applet already preloaded: \(appletId)", level: .debug)
            return
        }
        
        // 下载包
        let targetVersion = version ?? shared.appletManager.getAppletInfo(appletId)?.version ?? "1.0.0"
        
        shared.packageManager.downloadPackage(appletId: appletId, version: targetVersion) { result in
            switch result {
            case .success(let localPath):
                Logger.log("Preload package downloaded: \(localPath)", level: .debug)
                // 创建预加载运行时
                let runtime = MicroAppRuntime()
                runtime.initialize(appletId: appletId, version: targetVersion, query: nil, scene: nil)
                shared.preloadedRuntimes[appletId] = runtime
                
            case .failure(let error):
                Logger.log("Preload failed: \(error.localizedDescription)", level: .error)
            }
        }
    }
    
    /// 清除所有缓存
    public static func clearCache() {
        Logger.log("Clearing cache", level: .info)
        
        // 清除预加载的运行时
        shared.preloadedRuntimes.removeAll()
        
        // 清除包缓存
        shared.packageManager.clearAllPackages()
        
        // 清除存储
        shared.storageManager.clearAll()
        
        // 清除配置目录
        if let downloadDir = shared.config.downloadDirectory {
            try? FileManager.default.removeItem(at: downloadDir)
            try? FileManager.default.createDirectory(at: downloadDir, withIntermediateDirectories: true)
        }
        
        Logger.log("Cache cleared", level: .info)
    }
    
    // MARK: - 私有方法
    
    /// 下载并启动
    private func downloadAndLaunch(appletId: String, version: String, query: [String: String]?, scene: Int?) {
        Logger.log("Downloading package for: \(appletId)", level: .info)
        
        packageManager.downloadPackage(appletId: appletId, version: version) { [weak self] result in
            switch result {
            case .success:
                Logger.log("Package downloaded successfully", level: .debug)
                self?.performLaunch(appletId: appletId, version: version, query: query, scene: scene)
                
            case .failure(let error):
                Logger.log("Package download failed: \(error.localizedDescription)", level: .error)
                NotificationCenter.default.post(
                    name: .microAppLaunchFailed,
                    object: nil,
                    userInfo: ["appletId": appletId, "error": error]
                )
            }
        }
    }
    
    /// 获取版本信息并启动
    private func fetchAndLaunch(appletId: String, query: [String: String]?, scene: Int?) {
        appletManager.fetchAppletInfo(appletId: appletId) { [weak self] result in
            switch result {
            case .success(let appletInfo):
                let version = appletInfo.version
                self?.downloadAndLaunch(appletId: appletId, version: version, query: query, scene: scene)
                
            case .failure(let error):
                Logger.log("Fetch applet info failed: \(error.localizedDescription)", level: .error)
                NotificationCenter.default.post(
                    name: .microAppLaunchFailed,
                    object: nil,
                    userInfo: ["appletId": appletId, "error": error]
                )
            }
        }
    }
    
    /// 执行启动
    private func performLaunch(appletId: String, version: String?, query: [String: String]?, scene: Int?) {
        // 检查是否有预加载的运行时
        if let preloadedRuntime = preloadedRuntimes[appletId] {
            currentRuntime = preloadedRuntime
            preloadedRuntimes.removeValue(forKey: appletId)
        } else {
            currentRuntime = MicroAppRuntime()
        }
        
        // 初始化运行时
        let targetVersion = version ?? "1.0.0"
        currentRuntime?.initialize(appletId: appletId, version: targetVersion, query: query, scene: scene)
        
        // 获取小程序信息
        _currentApplet = appletManager.getAppletInfo(appletId)
        _currentApplet?.updateVersion(version ?? targetVersion)
        
        // 启动运行时
        currentRuntime?.start()
        
        // 发送启动通知
        NotificationCenter.default.post(
            name: .microAppDidLaunch,
            object: nil,
            userInfo: ["appletId": appletId, "version": targetVersion]
        )
        
        Logger.log("Applet launched successfully: \(appletId)", level: .info)
    }
}

// MARK: - 通知名称扩展
public extension Notification.Name {
    static let microAppDidLaunch = Notification.Name("MicroAppDidLaunch")
    static let microAppLaunchFailed = Notification.Name("MicroAppLaunchFailed")
    static let microAppDidClose = Notification.Name("MicroAppDidClose")
    static let microAppDidShow = Notification.Name("MicroAppDidShow")
    static let microAppDidHide = Notification.Name("MicroAppDidHide")
}
