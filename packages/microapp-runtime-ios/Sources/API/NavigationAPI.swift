import UIKit

/// 导航 API
public class NavigationAPI: RuntimeAPI {
    
    private weak var runtime: MicroAppRuntime?
    
    public init() {}
    
    public func register(in runtime: MicroAppRuntime) {
        self.runtime = runtime
    }
    
    /// 导航到页面
    public func navigateTo(_ options: [String: Any]) {
        guard let url = options["url"] as? String else { return }
        let params = options["params"] as? [String: Any] ?? [:]
        
        DispatchQueue.main.async {
            self.runtime?.navigateTo(pagePath: url, params: params)
        }
    }
    
    /// 关闭页面
    public func navigateBack(_ options: [String: Any]?) {
        let delta = options?["delta"] as? Int ?? 1
        
        DispatchQueue.main.async {
            for _ in 0..<delta {
                self.runtime?.navigateBack()
            }
        }
    }
    
    /// 切换 Tab
    public func switchTab(_ options: [String: Any]) {
        guard let url = options["url"] as? String else { return }
        
        DispatchQueue.main.async {
            NotificationCenter.default.post(
                name: .mpSwitchTab,
                object: nil,
                userInfo: ["url": url]
            )
        }
    }
    
    /// 重新加载页面
    public func reLaunch(_ options: [String: Any]) {
        guard let url = options["url"] as? String else { return }
        
        DispatchQueue.main.async {
            NotificationCenter.default.post(
                name: .mpReLaunch,
                object: nil,
                userInfo: ["url": url]
            )
        }
    }
    
    /// 重定向到页面
    public func redirectTo(_ options: [String: Any]) {
        guard let url = options["url"] as? String else { return }
        
        DispatchQueue.main.async {
            NotificationCenter.default.post(
                name: .mpRedirectTo,
                object: nil,
                userInfo: ["url": url]
            )
        }
    }
}

/// 导航管理器
public class NavigationManager {
    public static let shared = NavigationManager()
    
    private var navigationController: UINavigationController?
    private var tabBarController: UITabBarController?
    
    private init() {}
    
    /// 设置导航控制器
    public func setNavigationController(_ nav: UINavigationController) {
        self.navigationController = nav
    }
    
    /// 设置 TabBar 控制器
    public func setTabBarController(_ tabBar: UITabBarController) {
        self.tabBarController = tabBar
    }
    
    /// 导航到页面
    public func push(pagePath: String, params: [String: Any] = [:]) {
        // 创建页面渲染器
        let pageContext = PageContext(pagePath: pagePath)
        pageContext.data = params
        
        let renderer = MpPageRenderer()
        renderer.pageContext = pageContext
        
        navigationController?.pushViewController(renderer, animated: true)
    }
    
    /// 返回
    public func pop(delta: Int = 1) {
        if delta == 1 {
            navigationController?.popViewController(animated: true)
        } else {
            if let viewControllers = navigationController?.viewControllers {
                let count = viewControllers.count - delta
                if count >= 0, let vc = navigationController?.viewControllers[count] {
                    navigationController?.popToViewController(vc, animated: true)
                }
            }
        }
    }
    
    /// 切换 Tab
    public func switchTab(index: Int) {
        tabBarController?.selectedIndex = index
    }
    
    /// 重载页面
    public func reLaunch(pagePath: String) {
        navigationController?.popToRootViewController(animated: false)
        push(pagePath: pagePath)
    }
}

/// 导航通知名称
extension Notification.Name {
    public static let mpSwitchTab = Notification.Name("MpSwitchTab")
    public static let mpReLaunch = Notification.Name("MpReLaunch")
    public static let mpRedirectTo = Notification.Name("MpRedirectTo")
}
