import Foundation
import UIKit

/// 页面配置
struct PageConfig {
    let path: String
    let query: [String: String]?
    var navigationBarTitle: String?
    var navigationBarBackgroundColor: UIColor?
    var enablePullDownRefresh: Bool = false
}

/// 渲染引擎协议
protocol RenderEngineProtocol {
    func navigateTo(pagePath: String, query: [String: String]?)
    func navigateBack(delta: Int)
    func redirectTo(pagePath: String, query: [String: String]?)
    func switchTab(pagePath: String)
    func relaunch(pagePath: String, query: [String: String]?)
}

/// 渲染引擎
final class RenderEngine: RenderEngineProtocol {
    
    /// 渲染状态
    enum State {
        case idle
        case rendering
        case rendered
        case error
    }
    
    /// 当前状态
    private(set) var state: State = .idle
    
    /// 页面配置栈
    private(set) var pageConfigs: [PageConfig] = []
    
    /// 当前页面索引
    private(set) var currentPageIndex: Int = 0
    
    /// 根视图控制器
    private(set) var rootViewController: UIViewController?
    
    /// 错误信息
    private(set) var lastError: Error?
    
    /// 页面路径映射
    private var pagePathMapping: [String: String] = [:]
    
    init() {
        state = .idle
        Logger.log("RenderEngine initialized", level: .debug)
    }
    
    // MARK: - 页面导航
    
    /// 导航到页面
    func navigateTo(pagePath: String, query: [String: String]?) {
        let config = PageConfig(path: pagePath, query: query)
        pageConfigs.append(config)
        currentPageIndex = pageConfigs.count - 1
        
        state = .rendering
        performRender(pagePath: pagePath, query: query)
        
        Logger.log("RenderEngine navigated to: \(pagePath)", level: .debug)
    }
    
    /// 返回页面
    func navigateBack(delta: Int) {
        guard delta > 0 && currentPageIndex >= delta else {
            Logger.log("RenderEngine navigateBack failed: invalid delta", level: .error)
            return
        }
        
        // 移除页面
        for _ in 0..<delta {
            if !pageConfigs.isEmpty {
                pageConfigs.removeLast()
            }
        }
        
        currentPageIndex = max(0, pageConfigs.count - 1)
        
        // 渲染上一页
        if let lastConfig = pageConfigs.last {
            performRender(pagePath: lastConfig.path, query: lastConfig.query)
        }
        
        Logger.log("RenderEngine navigated back, current page: \(currentPageIndex)", level: .debug)
    }
    
    /// 重定向到页面
    func redirectTo(pagePath: String, query: [String: String]?) {
        // 替换当前页面
        if !pageConfigs.isEmpty {
            pageConfigs.removeLast()
        }
        
        let config = PageConfig(path: pagePath, query: query)
        pageConfigs.append(config)
        currentPageIndex = 0
        
        state = .rendering
        performRender(pagePath: pagePath, query: query)
        
        Logger.log("RenderEngine redirected to: \(pagePath)", level: .debug)
    }
    
    /// 切换Tab页面
    func switchTab(pagePath: String) {
        // 清除所有页面栈
        pageConfigs.removeAll()
        
        let config = PageConfig(path: pagePath, query: nil)
        pageConfigs.append(config)
        currentPageIndex = 0
        
        state = .rendering
        performRender(pagePath: pagePath, query: nil)
        
        Logger.log("RenderEngine switched to tab: \(pagePath)", level: .debug)
    }
    
    /// 重新启动小程序
    func relaunch(pagePath: String, query: [String: String]?) {
        // 清除页面栈
        pageConfigs.removeAll()
        
        let config = PageConfig(path: pagePath, query: query)
        pageConfigs.append(config)
        currentPageIndex = 0
        
        state = .rendering
        performRender(pagePath: pagePath, query: query)
        
        Logger.log("RenderEngine relaunched to: \(pagePath)", level: .debug)
    }
    
    // MARK: - 导航栏操作
    
    /// 设置导航栏标题
    func setNavigationBarTitle(_ title: String) {
        guard !pageConfigs.isEmpty else { return }
        
        pageConfigs[currentPageIndex].navigationBarTitle = title
        
        // 更新UI
        NotificationCenter.default.post(
            name: .renderEngineNavigationBarUpdate,
            object: nil,
            userInfo: ["title": title]
        )
    }
    
    /// 设置导航栏背景色
    func setNavigationBarBackgroundColor(_ color: UIColor) {
        guard !pageConfigs.isEmpty else { return }
        
        pageConfigs[currentPageIndex].navigationBarBackgroundColor = color
        
        NotificationCenter.default.post(
            name: .renderEngineNavigationBarUpdate,
            object: nil,
            userInfo: ["backgroundColor": color]
        )
    }
    
    /// 显示下拉刷新
    func showPullDownRefresh() {
        pageConfigs[currentPageIndex].enablePullDownRefresh = true
        
        NotificationCenter.default.post(
            name: .renderEnginePullDownRefresh,
            object: nil,
            userInfo: ["enabled": true]
        )
    }
    
    /// 隐藏下拉刷新
    func hidePullDownRefresh() {
        pageConfigs[currentPageIndex].enablePullDownRefresh = false
        
        NotificationCenter.default.post(
            name: .renderEnginePullDownRefresh,
            object: nil,
            userInfo: ["enabled": false]
        )
    }
    
    // MARK: - 私有方法
    
    /// 执行渲染
    private func performRender(pagePath: String, query: [String: String]?) {
        // 模拟渲染过程
        state = .rendering
        
        // 解析页面路径
        let resolvedPath = resolvePagePath(pagePath)
        
        // 加载页面资源
        loadPageResource(path: resolvedPath) { [weak self] result in
            switch result {
            case .success:
                self?.state = .rendered
                NotificationCenter.default.post(
                    name: .renderEnginePageRendered,
                    object: nil,
                    userInfo: ["path": pagePath]
                )
                
            case .failure(let error):
                self?.state = .error
                self?.lastError = error
                Logger.log("RenderEngine render failed: \(error.localizedDescription)", level: .error)
            }
        }
    }
    
    /// 解析页面路径
    private func resolvePagePath(_ path: String) -> String {
        // 处理页面路径别名
        if let mappedPath = pagePathMapping[path] {
            return mappedPath
        }
        return path
    }
    
    /// 加载页面资源
    private func loadPageResource(path: String, completion: @escaping (Result<Void, Error>) -> Void) {
        // 模拟资源加载
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            completion(.success(()))
        }
    }
    
    /// 注册页面路径映射
    func registerPagePathMapping(_ mapping: [String: String]) {
        pagePathMapping.merge(mapping) { _, new in new }
    }
}

// MARK: - 通知名称扩展
public extension Notification.Name {
    static let renderEngineNavigationBarUpdate = Notification.Name("RenderEngineNavigationBarUpdate")
    static let renderEnginePullDownRefresh = Notification.Name("RenderEnginePullDownRefresh")
    static let renderEnginePageRendered = Notification.Name("RenderEnginePageRendered")
}
