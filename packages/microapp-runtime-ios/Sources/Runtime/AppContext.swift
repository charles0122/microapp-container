import Foundation

/// App 上下文
public class AppContext {
    public static let shared = AppContext()
    
    public var globalData: [String: Any] = [:]
    public var pages: [String: PageContext] = [:]
    public var currentPage: PageContext?
    public var miniApp: MiniApp?
    
    /// App 配置
    public var appConfig: [String: Any] = [:]
    
    /// 全局样式
    public var globalStyle: [String: Any] = [:]
    
    /// TabBar 配置
    public var tabBarConfig: TabBarConfig?
    
    private init() {}
    
    /// 注册小程序
    public func registerMiniApp(_ miniApp: MiniApp) {
        self.miniApp = miniApp
        self.appConfig = [
            "pages": miniApp.config.pages,
            "globalStyle": miniApp.config.globalStyle
        ]
    }
    
    /// 获取页面上下文
    public func getPageContext(_ pagePath: String) -> PageContext? {
        return pages[pagePath]
    }
    
    /// 注册页面上下文
    public func registerPageContext(_ pagePath: String, context: PageContext) {
        pages[pagePath] = context
    }
    
    /// 设置全局数据
    public func setGlobalData(_ data: [String: Any]) {
        globalData.merge(data) { _, new in new }
        NotificationCenter.default.post(name: .mpGlobalDataChanged, object: nil)
    }
    
    /// 获取全局数据项
    public func getGlobalData(_ key: String) -> Any? {
        return globalData[key]
    }
}

/// 全局数据变更通知
extension Notification.Name {
    public static let mpGlobalDataChanged = Notification.Name("MpGlobalDataChanged")
}
