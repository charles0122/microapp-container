import Foundation
import UIKit

/// MicroApp 运行时入口
public class MicroAppRuntime {
    
    public static let shared = MicroAppRuntime()
    
    private var appContext: AppContext
    private var jsEngine: JSEngine?
    
    private init() {
        self.appContext = AppContext.shared
    }
    
    /// 初始化运行时
    public func initialize() {
        setupJSEngine()
        setupGlobalAPIs()
    }
    
    /// 设置 JS 引擎
    private func setupJSEngine() {
        jsEngine = JavaScriptCoreEngine()
        jsEngine?.initialize()
    }
    
    /// 设置全局 API
    private func setupGlobalAPIs() {
        // 注册存储 API
        registerAPI(StorageAPI())
        // 注册 UI API
        registerAPI(UIAPI())
        // 注册导航 API
        registerAPI(NavigationAPI())
        // 注册网络 API
        registerAPI(NetworkAPI())
        // 注册系统 API
        registerAPI(SystemAPI())
    }
    
    /// 注册 API
    private func registerAPI(_ api: RuntimeAPI) {
        api.register(in: self)
    }
    
    /// 加载小程序
    public func loadMiniApp(config: MiniAppConfig, completion: @escaping (Result<MiniApp, Error>) -> Void) {
        // 创建小程序实例
        let miniApp = MiniApp(config: config, jsEngine: jsEngine)
        
        // 加载页面
        miniApp.load { result in
            switch result {
            case .success:
                self.appContext.registerMiniApp(miniApp)
                completion(.success(miniApp))
            case .failure(let error):
                completion(.failure(error))
            }
        }
    }
    
    /// 获取当前页面上下文
    public func getCurrentPageContext() -> PageContext? {
        return appContext.currentPage
    }
    
    /// 导航到页面
    public func navigateTo(pagePath: String, params: [String: Any] = [:]) {
        let pageContext = PageContext(pagePath: pagePath)
        pageContext.data = params
        appContext.currentPage = pageContext
        
        NotificationCenter.default.post(
            name: .mpNavigateTo,
            object: nil,
            userInfo: ["pagePath": pagePath, "params": params]
        )
    }
    
    /// 返回页面
    public func navigateBack() {
        NotificationCenter.default.post(name: .mpNavigateBack, object: nil)
    }
    
    /// 执行 JS 代码
    public func executeJS(_ code: String, completion: ((Result<Any?, Error>) -> Void)? = nil) {
        jsEngine?.execute(code) { result in
            DispatchQueue.main.async {
                completion?(result)
            }
        }
    }
    
    /// 调用 JS 方法
    public func callJSMethod(_ methodName: String, args: [String: Any] = [:], completion: ((Result<Any?, Error>) -> Void)? = nil) {
        let script = "\(methodName)(\(args.map { "\"\($0.key)\": \($0.value)" }.joined(separator: ",")))"
        executeJS(script, completion: completion)
    }
}

/// 小程序配置
public struct MiniAppConfig {
    public let appId: String
    public let name: String
    public let pages: [String]
    public let globalStyle: [String: Any]
    public let tabBar: TabBarConfig?
    
    public init(appId: String, name: String, pages: [String], globalStyle: [String: Any] = [:], tabBar: TabBarConfig? = nil) {
        self.appId = appId
        self.name = name
        self.pages = pages
        self.globalStyle = globalStyle
        self.tabBar = tabBar
    }
}

/// TabBar 配置
public struct TabBarConfig {
    public let items: [TabBarItem]
    public let style: [String: Any]
    
    public init(items: [TabBarItem], style: [String: Any] = [:]) {
        self.items = items
        self.style = style
    }
}

/// TabBar 项目
public struct TabBarItem {
    public let text: String
    public let iconPath: String
    public let selectedIconPath: String
    
    public init(text: String, iconPath: String, selectedIconPath: String) {
        self.text = text
        self.iconPath = iconPath
        self.selectedIconPath = selectedIconPath
    }
}

/// 小程序实例
public class MiniApp {
    public let config: MiniAppConfig
    private let jsEngine: JSEngine?
    private var pageContexts: [String: PageContext] = [:]
    
    init(config: MiniAppConfig, jsEngine: JSEngine?) {
        self.config = config
        self.jsEngine = jsEngine
    }
    
    /// 加载小程序
    func load(completion: @escaping (Result<Void, Error>) -> Void) {
        // 初始化页面
        for pagePath in config.pages {
            let context = PageContext(pagePath: pagePath)
            pageContexts[pagePath] = context
        }
        
        // 执行小程序 JS
        let initScript = """
        App({
            onLaunch: function() {
                console.log('MiniApp launched');
            }
        });
        """
        jsEngine?.execute(initScript) { result in
            switch result {
            case .success:
                completion(.success(()))
            case .failure(let error):
                completion(.failure(error))
            }
        }
    }
    
    /// 获取页面上下文
    func getPageContext(_ pagePath: String) -> PageContext? {
        return pageContexts[pagePath]
    }
}

/// 运行时 API 协议
public protocol RuntimeAPI {
    func register(in runtime: MicroAppRuntime)
}

/// 通知名称扩展
extension Notification.Name {
    public static let mpNavigateTo = Notification.Name("MpNavigateTo")
    public static let mpNavigateBack = Notification.Name("MpNavigateBack")
    public static let mpDataChanged = Notification.Name("MpDataChanged")
}
