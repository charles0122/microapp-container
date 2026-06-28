import Foundation
import UIKit

/// API桥接器 - 实现标准小程序API
final class APIBridge {
    
    /// API调用结果回调
    typealias APICompletion<T> = (Result<T, Error>) -> Void
    
    /// 存储管理器引用
    private weak var storageManager: StorageManager?
    
    /// 网络管理器引用
    private var networkManager: NetworkManager?
    
    /// 运行时引用
    private weak var runtime: MicroAppRuntime?
    
    init() {
        Logger.log("APIBridge initialized", level: .debug)
    }
    
    /// 配置桥接器
    func configure(storageManager: StorageManager, runtime: MicroAppRuntime) {
        self.storageManager = storageManager
        self.runtime = runtime
    }
    
    // MARK: - Storage API
    
    /// 设置存储
    func setStorage(_ key: String, value: Any, completion: APICompletion<Void>?) {
        guard let storage = storageManager else {
            completion?(.failure(APIBridgeError.notInitialized))
            return
        }
        
        do {
            try storage.set(value, forKey: key)
            completion?(.success(()))
        } catch {
            completion?(.failure(error))
        }
    }
    
    /// 异步设置存储
    func setStorage(_ key: String, value: Any) async throws {
        guard let storage = storageManager else {
            throw APIBridgeError.notInitialized
        }
        
        try storage.set(value, forKey: key)
    }
    
    /// 获取存储
    func getStorage<T>(_ key: String, completion: APICompletion<T>?) {
        guard let storage = storageManager else {
            completion?(.failure(APIBridgeError.notInitialized))
            return
        }
        
        do {
            let value: T = try storage.get(forKey: key)
            completion?(.success(value))
        } catch {
            completion?(.failure(error))
        }
    }
    
    /// 异步获取存储
    func getStorage<T>(_ key: String) async throws -> T {
        guard let storage = storageManager else {
            throw APIBridgeError.notInitialized
        }
        
        return try storage.get(forKey: key)
    }
    
    /// 移除存储
    func removeStorage(_ key: String, completion: APICompletion<Void>?) {
        guard let storage = storageManager else {
            completion?(.failure(APIBridgeError.notInitialized))
            return
        }
        
        do {
            try storage.remove(forKey: key)
            completion?(.success(()))
        } catch {
            completion?(.failure(error))
        }
    }
    
    /// 清除所有存储
    func clearStorage(completion: APICompletion<Void>?) {
        guard let storage = storageManager else {
            completion?(.failure(APIBridgeError.notInitialized))
            return
        }
        
        do {
            try storage.clearAll()
            completion?(.success(()))
        } catch {
            completion?(.failure(error))
        }
    }
    
    /// 获取存储信息
    func getStorageInfo(completion: APICompletion<StorageInfo>?) {
        guard let storage = storageManager else {
            completion?(.failure(APIBridgeError.notInitialized))
            return
        }
        
        let info = storage.getStorageInfo()
        completion?(.success(info))
    }
    
    // MARK: - UI API
    
    /// 显示Toast
    func showToast(_ title: String, icon: String? = nil, duration: TimeInterval = 2.0) {
        NotificationCenter.default.post(
            name: .appletUIShowToast,
            object: nil,
            userInfo: ["title": title, "icon": icon ?? "", "duration": duration]
        )
    }
    
    /// 显示模态对话框
    func showModal(_ config: ModalConfig, completion: APICompletion<ModalResult>?) {
        NotificationCenter.default.post(
            name: .appletUIShowModal,
            object: nil,
            userInfo: ["config": config]
        )
        
        // 等待用户响应
        // 实际实现中需要处理回调
    }
    
    /// 显示加载
    func showLoading(_ title: String = "加载中...") {
        NotificationCenter.default.post(
            name: .appletUIShowLoading,
            object: nil,
            userInfo: ["title": title]
        )
    }
    
    /// 隐藏加载
    func hideLoading() {
        NotificationCenter.default.post(
            name: .appletUIHideLoading,
            object: nil,
            userInfo: nil
        )
    }
    
    /// 设置导航栏标题
    func setNavigationBarTitle(_ title: String) {
        NotificationCenter.default.post(
            name: .appletUISetNavigationBarTitle,
            object: nil,
            userInfo: ["title": title]
        )
    }
    
    /// 设置导航栏颜色
    func setNavigationBarColor(_ backgroundColor: UIColor, foregroundColor: UIColor) {
        NotificationCenter.default.post(
            name: .appletUISetNavigationBarColor,
            object: nil,
            userInfo: ["backgroundColor": backgroundColor, "foregroundColor": foregroundColor]
        )
    }
    
    // MARK: - Navigation API
    
    /// 导航到页面
    func navigateTo(pagePath: String, query: [String: String]? = nil) {
        runtime?.navigateTo(pagePath: pagePath, query: query)
    }
    
    /// 返回页面
    func navigateBack(delta: Int = 1) {
        runtime?.navigateBack(delta: delta)
    }
    
    /// 重定向到页面
    func redirectTo(pagePath: String, query: [String: String]? = nil) {
        runtime?.redirectTo(pagePath: pagePath, query: query)
    }
    
    /// 切换Tab页面
    func switchTab(pagePath: String) {
        runtime?.switchTab(pagePath: pagePath)
    }
    
    /// 重新启动小程序
    func reLaunch(pagePath: String, query: [String: String]? = nil) {
        runtime?.relaunch(pagePath: pagePath, query: query)
    }
    
    // MARK: - System API
    
    /// 获取系统信息
    func getSystemInfo(completion: APICompletion<SystemInfo>?) {
        let info = SystemInfo.current()
        completion?(.success(info))
    }
    
    /// 异步获取系统信息
    func getSystemInfo() async -> SystemInfo {
        return SystemInfo.current()
    }
    
    /// 获取网络类型
    func getNetworkType(completion: APICompletion<NetworkType>?) {
        let type = NetworkManager.shared.getCurrentNetworkType()
        completion?(.success(type))
    }
    
    // MARK: - Device API
    
    /// 短震动
    func vibrateShort(completion: APICompletion<Void>?) {
        DeviceManager.shared.vibrateShort()
        completion?(.success(()))
    }
    
    /// 长震动
    func vibrateLong(completion: APICompletion<Void>?) {
        DeviceManager.shared.vibrateLong()
        completion?(.success(()))
    }
    
    // MARK: - Network API
    
    /// 发送网络请求
    func request(_ config: RequestConfig, completion: APICompletion<ResponseData>?) {
        NetworkManager.shared.request(config) { result in
            switch result {
            case .success(let response):
                completion?(.success(response))
            case .failure(let error):
                completion?(.failure(error))
            }
        }
    }
    
    /// 下载文件
    func downloadFile(_ url: String, completion: APICompletion<String>?) {
        NetworkManager.shared.downloadFile(url: url) { result in
            completion?(result)
        }
    }
}

// MARK: - Supporting Types

/// API桥接错误
enum APIBridgeError: LocalizedError {
    case notInitialized
    case invalidParameters
    case networkError
    case storageError
    
    var errorDescription: String? {
        switch self {
        case .notInitialized:
            return "APIBridge not initialized"
        case .invalidParameters:
            return "Invalid parameters"
        case .networkError:
            return "Network error"
        case .storageError:
            return "Storage error"
        }
    }
}

/// 模态对话框配置
struct ModalConfig {
    var title: String = ""
    var content: String = ""
    var confirmText: String = "确定"
    var cancelText: String = "取消"
    var showCancel: Bool = true
}

/// 模态对话框结果
struct ModalResult {
    var confirm: Bool
    var cancel: Bool
}

/// 存储信息
struct StorageInfo {
    var keys: [String]
    var currentSize: Int
    var limitSize: Int
}

/// 系统信息
struct SystemInfo {
    var brand: String
    var model: String
    var system: String
    var version: String
    var platform: String
    var screenWidth: CGFloat
    var screenHeight: CGFloat
    var statusBarHeight: CGFloat
    var language: String
    var SDKVersion: String
    
    static func current() -> SystemInfo {
        let screen = UIScreen.main.bounds
        return SystemInfo(
            brand: "Apple",
            model: UIDevice.current.model,
            system: UIDevice.current.systemName,
            version: UIDevice.current.systemVersion,
            platform: "iOS",
            screenWidth: screen.width,
            screenHeight: screen.height,
            statusBarHeight: UIApplication.shared.statusBarFrame.height,
            language: Locale.current.languageCode ?? "zh",
            SDKVersion: "1.0.0"
        )
    }
}

/// 网络类型
enum NetworkType: String {
    case wifi = "wifi"
    case cellular = "cellular"
    case none = "none"
    case unknown = "unknown"
}

/// 请求配置
struct RequestConfig {
    var url: String
    var method: String = "GET"
    var header: [String: String]?
    var data: Data?
    var timeout: TimeInterval = 30.0
}

/// 响应数据
struct ResponseData {
    var data: Data
    var statusCode: Int
    var header: [String: String]?
}
