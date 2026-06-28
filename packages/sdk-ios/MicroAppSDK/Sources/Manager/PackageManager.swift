import Foundation

/// 包管理器 - 管理小程序包的下载、缓存、更新等
final class PackageManager {
    
    /// 下载任务缓存
    private var downloadTasks: [String: URLSessionDownloadTask] = [:]
    
    /// 下载进度回调
    private var progressHandlers: [String: (Double) -> Void] = [:]
    
    /// 下载完成回调
    private var completionHandlers: [String: (Result<String, Error>) -> Void] = [:]
    
    /// 包缓存目录
    private var packageCacheDirectory: URL?
    
    /// URL会话
    private lazy var urlSession: URLSession = {
        let config = URLSessionConfiguration.default
        config.timeoutIntervalForRequest = 30
        config.timeoutIntervalForResource = 300
        return URLSession(configuration: config, delegate: nil, delegateQueue: .main)
    }()
    
    init() {
        setupCacheDirectory()
        Logger.log("PackageManager initialized", level: .debug)
    }
    
    /// 配置缓存目录
    private func setupCacheDirectory() {
        let cacheDir = FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask).first
        packageCacheDirectory = cacheDir?.appendingPathComponent("MicroAppSDK/Packages")
        
        if let cacheDir = packageCacheDirectory {
            try? FileManager.default.createDirectory(at: cacheDir, withIntermediateDirectories: true)
        }
    }
    
    // MARK: - 包下载
    
    /// 检查包是否已下载
    func isPackageDownloaded(appletId: String, version: String) -> Bool {
        let packagePath = getPackagePath(appletId: appletId, version: version)
        return FileManager.default.fileExists(atPath: packagePath.path)
    }
    
    /// 下载小程序包
    func downloadPackage(appletId: String, version: String, completion: @escaping (Result<String, Error>) -> Void) {
        // 检查是否已下载
        if isPackageDownloaded(appletId: appletId, version: version) {
            let packagePath = getPackagePath(appletId: appletId, version: version)
            completion(.success(packagePath.path))
            return
        }
        
        // 构造下载URL
        let downloadUrl = "\(MicroAppSDK.shared.config.serverUrl)/api/package/\(appletId)/\(version)"
        
        guard let url = URL(string: downloadUrl) else {
            completion(.failure(PackageManagerError.invalidURL))
            return
        }
        
        Logger.log("Downloading package: \(appletId), version: \(version)", level: .info)
        
        // 创建下载任务
        let task = urlSession.downloadTask(with: url) { [weak self] tempURL, response, error in
            guard let self = self else { return }
            
            // 移除下载任务
            self.downloadTasks.removeValue(forKey: "\(appletId)_\(version)")
            
            if let error = error {
                Logger.log("Package download failed: \(error.localizedDescription)", level: .error)
                completion(.failure(error))
                return
            }
            
            guard let tempURL = tempURL else {
                completion(.failure(PackageManagerError.noData))
                return
            }
            
            // 移动文件到缓存目录
            do {
                let destinationPath = self.getPackagePath(appletId: appletId, version: version)
                
                // 删除已存在的文件
                if FileManager.default.fileExists(atPath: destinationPath.path) {
                    try FileManager.default.removeItem(at: destinationPath)
                }
                
                // 创建目录（如果不存在）
                try FileManager.default.createDirectory(
                    at: destinationPath.deletingLastPathComponent(),
                    withIntermediateDirectories: true
                )
                
                // 移动文件
                try FileManager.default.moveItem(at: tempURL, to: destinationPath)
                
                Logger.log("Package downloaded successfully: \(destinationPath.path)", level: .info)
                completion(.success(destinationPath.path))
                
            } catch {
                Logger.log("Package move failed: \(error.localizedDescription)", level: .error)
                completion(.failure(error))
            }
        }
        
        // 保存下载任务
        let taskKey = "\(appletId)_\(version)"
        downloadTasks[taskKey] = task
        completionHandlers[taskKey] = completion
        
        // 开始下载
        task.resume()
    }
    
    /// 取消下载
    func cancelDownload(appletId: String, version: String) {
        let taskKey = "\(appletId)_\(version)"
        downloadTasks[taskKey]?.cancel()
        downloadTasks.removeValue(forKey: taskKey)
        progressHandlers.removeValue(forKey: taskKey)
        completionHandlers.removeValue(forKey: taskKey)
        
        Logger.log("Package download cancelled: \(appletId), version: \(version)", level: .debug)
    }
    
    /// 获取下载进度
    func getDownloadProgress(appletId: String, version: String) -> Double {
        let taskKey = "\(appletId)_\(version)"
        return progressHandlers[taskKey] != nil ? 0.0 : -1.0 // -1表示没有进度回调
    }
    
    // MARK: - 包管理
    
    /// 获取包路径
    func getPackagePath(appletId: String, version: String) -> URL {
        return packageCacheDirectory!
            .appendingPathComponent(appletId)
            .appendingPathComponent(version)
            .appendingPathExtension("zip")
    }
    
    /// 获取已下载的包版本列表
    func getDownloadedVersions(appletId: String) -> [String] {
        let appletDir = packageCacheDirectory?.appendingPathComponent(appletId)
        
        guard let dir = appletDir,
              let contents = try? FileManager.default.contentsOfDirectory(atPath: dir.path) else {
            return []
        }
        
        return contents
            .filter { $0.hasSuffix(".zip") }
            .map { $0.replacingOccurrences(of: ".zip", with: "") }
    }
    
    /// 删除指定版本的包
    func deletePackage(appletId: String, version: String) throws {
        let packagePath = getPackagePath(appletId: appletId, version: version)
        
        if FileManager.default.fileExists(atPath: packagePath.path) {
            try FileManager.default.removeItem(at: packagePath)
            Logger.log("Package deleted: \(appletId), version: \(version)", level: .info)
        }
    }
    
    /// 清除所有包缓存
    func clearAllPackages() {
        guard let cacheDir = packageCacheDirectory else { return }
        
        try? FileManager.default.removeItem(at: cacheDir)
        try? FileManager.default.createDirectory(at: cacheDir, withIntermediateDirectories: true)
        
        downloadTasks.removeAll()
        progressHandlers.removeAll()
        completionHandlers.removeAll()
        
        Logger.log("All packages cleared", level: .info)
    }
    
    /// 获取包缓存大小
    func getCacheSize() -> Int64 {
        guard let cacheDir = packageCacheDirectory else { return 0 }
        
        var totalSize: Int64 = 0
        
        if let enumerator = FileManager.default.enumerator(at: cacheDir, includingPropertiesForKeys: [.fileSizeKey]) {
            while let fileURL = enumerator.nextObject() as? URL {
                if let fileSize = try? fileURL.resourceValues(forKeys: [.fileSizeKey]).fileSize {
                    totalSize += Int64(fileSize)
                }
            }
        }
        
        return totalSize
    }
    
    /// 获取格式化后的缓存大小
    func getFormattedCacheSize() -> String {
        let size = getCacheSize()
        return ByteCountFormatter.string(fromByteCount: size, countStyle: .file)
    }
    
    // MARK: - 包解压
    
    /// 解压小程序包
    func extractPackage(appletId: String, version: String, to destination: URL? = nil) throws -> URL {
        let packagePath = getPackagePath(appletId: appletId, version: version)
        
        guard FileManager.default.fileExists(atPath: packagePath.path) else {
            throw PackageManagerError.packageNotFound
        }
        
        let extractDir = destination ?? packageCacheDirectory!.appendingPathComponent(appletId).appendingPathComponent(version)
        
        // 创建解压目录
        try FileManager.default.createDirectory(at: extractDir, withIntermediateDirectories: true)
        
        // 解压（实际实现中使用 ZIPFoundation 或类似库）
        try unzipFile(at: packagePath, to: extractDir)
        
        Logger.log("Package extracted: \(extractDir.path)", level: .debug)
        
        return extractDir
    }
    
    /// 解压文件（简化实现）
    private func unzipFile(at source: URL, to destination: URL) throws {
        // 这里需要集成 ZIP 库进行实际解压
        // 简化实现：复制文件
        try FileManager.default.copyItem(at: source, to: destination.appendingPathComponent("package.zip"))
    }
}

// MARK: - Error Types

enum PackageManagerError: LocalizedError {
    case invalidURL
    case noData
    case downloadFailed
    case packageNotFound
    case extractionFailed
    
    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "Invalid download URL"
        case .noData:
            return "No data received"
        case .downloadFailed:
            return "Download failed"
        case .packageNotFound:
            return "Package not found"
        case .extractionFailed:
            return "Package extraction failed"
        }
    }
}
