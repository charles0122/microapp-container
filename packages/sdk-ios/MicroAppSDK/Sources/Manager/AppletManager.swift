import Foundation

/// 小程序管理器 - 管理小程序的安装、更新、版本等
final class AppletManager {
    
    /// 小程序信息缓存
    private var appletCache: [String: AppletInfo] = [:]
    
    /// 本地小程序列表
    private var localApplets: [String: AppletInfo] = [:]
    
    /// 服务器地址
    private var serverUrl: String = ""
    
    /// 应用ID
    private var appId: String = ""
    
    /// 应用密钥
    private var appSecret: String = ""
    
    init() {
        loadLocalApplets()
        Logger.log("AppletManager initialized", level: .debug)
    }
    
    /// 配置管理器
    func configure(appId: String, appSecret: String, serverUrl: String) {
        self.appId = appId
        self.appSecret = appSecret
        self.serverUrl = serverUrl
    }
    
    // MARK: - 小程序信息
    
    /// 获取小程序信息（优先从缓存）
    func getAppletInfo(_ appletId: String) -> AppletInfo? {
        if let cached = appletCache[appletId] {
            return cached
        }
        
        if let local = localApplets[appletId] {
            appletCache[appletId] = local
            return local
        }
        
        return nil
    }
    
    /// 获取本地小程序列表
    func getLocalApplets() -> [AppletInfo] {
        return Array(localApplets.values)
    }
    
    /// 获取已下载的小程序列表
    func getDownloadedApplets() -> [AppletInfo] {
        return localApplets.values.filter { $0.isDownloaded }.map { $0 }
    }
    
    // MARK: - 远程操作
    
    /// 从服务器获取小程序信息
    func fetchAppletInfo(appletId: String, completion: @escaping (Result<AppletInfo, Error>) -> Void) {
        let url = "\(serverUrl)/api/applet/info/\(appletId)"
        
        guard let requestUrl = URL(string: url) else {
            completion(.failure(AppletManagerError.invalidURL))
            return
        }
        
        var request = URLRequest(url: requestUrl)
        request.httpMethod = "GET"
        request.addValue("application/json", forHTTPHeaderField: "Content-Type")
        
        URLSession.shared.dataTask(with: request) { [weak self] data, response, error in
            if let error = error {
                Logger.log("Fetch applet info failed: \(error.localizedDescription)", level: .error)
                completion(.failure(error))
                return
            }
            
            guard let data = data else {
                completion(.failure(AppletManagerError.noData))
                return
            }
            
            do {
                let appletInfo = try JSONDecoder().decode(AppletInfo.self, from: data)
                self?.appletCache[appletId] = appletInfo
                completion(.success(appletInfo))
            } catch {
                Logger.log("Decode applet info failed: \(error.localizedDescription)", level: .error)
                completion(.failure(error))
            }
        }.resume()
    }
    
    /// 获取小程序列表
    func fetchAppletList(completion: @escaping (Result<[AppletInfo], Error>) -> Void) {
        let url = "\(serverUrl)/api/applet/list"
        
        guard let requestUrl = URL(string: url) else {
            completion(.failure(AppletManagerError.invalidURL))
            return
        }
        
        var request = URLRequest(url: requestUrl)
        request.httpMethod = "GET"
        
        URLSession.shared.dataTask(with: request) { [weak self] data, response, error in
            if let error = error {
                completion(.failure(error))
                return
            }
            
            guard let data = data else {
                completion(.failure(AppletManagerError.noData))
                return
            }
            
            do {
                let applets = try JSONDecoder().decode([AppletInfo].self, from: data)
                applets.forEach { self?.appletCache[$0.id] = $0 }
                completion(.success(applets))
            } catch {
                completion(.failure(error))
            }
        }.resume()
    }
    
    /// 搜索小程序
    func searchApplets(keyword: String, completion: @escaping (Result<[AppletInfo], Error>) -> Void) {
        let url = "\(serverUrl)/api/applet/search?keyword=\(keyword.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? "")"
        
        guard let requestUrl = URL(string: url) else {
            completion(.failure(AppletManagerError.invalidURL))
            return
        }
        
        var request = URLRequest(url: requestUrl)
        request.httpMethod = "GET"
        
        URLSession.shared.dataTask(with: request) { data, response, error in
            if let error = error {
                completion(.failure(error))
                return
            }
            
            guard let data = data else {
                completion(.failure(AppletManagerError.noData))
                return
            }
            
            do {
                let applets = try JSONDecoder().decode([AppletInfo].self, from: data)
                completion(.success(applets))
            } catch {
                completion(.failure(error))
            }
        }.resume()
    }
    
    // MARK: - 本地存储
    
    /// 添加小程序到本地列表
    func addLocalApplet(_ applet: AppletInfo) {
        localApplets[applet.id] = applet
        appletCache[applet.id] = applet
        saveLocalApplets()
    }
    
    /// 更新小程序信息
    func updateLocalApplet(_ applet: AppletInfo) {
        localApplets[applet.id] = applet
        appletCache[applet.id] = applet
        saveLocalApplets()
    }
    
    /// 删除本地小程序
    func removeLocalApplet(_ appletId: String) {
        localApplets.removeValue(forKey: appletId)
        saveLocalApplets()
    }
    
    /// 标记小程序已下载
    func markAppletDownloaded(_ appletId: String, version: String, localPath: String) {
        if var applet = localApplets[appletId] {
            applet.updateVersion(version)
            applet.localPath = localPath
            applet.isDownloaded = true
            localApplets[appletId] = applet
            saveLocalApplets()
        } else if let cached = appletCache[appletId] {
            var newApplet = cached
            newApplet.updateVersion(version)
            newApplet.localPath = localPath
            newApplet.isDownloaded = true
            localApplets[appletId] = newApplet
            saveLocalApplets()
        }
    }
    
    // MARK: - 私有方法
    
    /// 从磁盘加载本地小程序列表
    private func loadLocalApplets() {
        guard let data = UserDefaults.standard.data(forKey: "MicroAppSDK.LocalApplets") else {
            return
        }
        
        do {
            localApplets = try JSONDecoder().decode([String: AppletInfo].self, from: data)
        } catch {
            Logger.log("Load local applets failed: \(error.localizedDescription)", level: .error)
        }
    }
    
    /// 保存本地小程序列表到磁盘
    private func saveLocalApplets() {
        do {
            let data = try JSONEncoder().encode(localApplets)
            UserDefaults.standard.set(data, forKey: "MicroAppSDK.LocalApplets")
        } catch {
            Logger.log("Save local applets failed: \(error.localizedDescription)", level: .error)
        }
    }
}

// MARK: - Error Types

enum AppletManagerError: LocalizedError {
    case invalidURL
    case noData
    case downloadFailed
    case installFailed
    case uninstallFailed
    
    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "Invalid URL"
        case .noData:
            return "No data received"
        case .downloadFailed:
            return "Download failed"
        case .installFailed:
            return "Install failed"
        case .uninstallFailed:
            return "Uninstall failed"
        }
    }
}
