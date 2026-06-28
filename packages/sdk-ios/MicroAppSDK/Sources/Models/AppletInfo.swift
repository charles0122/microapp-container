import Foundation

/// 小程序信息模型
public struct AppletInfo: Codable, Equatable {
    
    /// 小程序ID
    public let id: String
    
    /// 小程序名称
    public var name: String
    
    /// 小程序图标
    public var icon: String?
    
    /// 当前版本
    public var version: String
    
    /// 最新版本
    public var latestVersion: String?
    
    /// 小程序描述
    public var description: String?
    
    /// 开发者
    public var developer: String?
    
    /// 分类
    public var category: String?
    
    /// 标签
    public var tags: [String]?
    
    /// 截图列表
    public var screenshots: [String]?
    
    /// 本地路径
    public var localPath: String?
    
    /// 是否已下载
    public var isDownloaded: Bool
    
    /// 创建时间
    public var createdAt: Date?
    
    /// 更新时间
    public var updatedAt: Date?
    
    /// 启动页面
    public var entryPagePath: String?
    
    /// 启动参数
    public var launchQuery: [String: String]?
    
    /// 启动场景值
    public var scene: Int?
    
    /// 权限列表
    public var permissions: [String]?
    
    public init(id: String, name: String, version: String = "1.0.0") {
        self.id = id
        self.name = name
        self.version = version
        self.isDownloaded = false
    }
    
    /// 更新版本信息
    public mutating func updateVersion(_ newVersion: String) {
        self.version = newVersion
        self.updatedAt = Date()
    }
    
    /// 设置本地路径
    public mutating func setLocalPath(_ path: String) {
        self.localPath = path
        self.isDownloaded = true
    }
    
    /// 检查是否有新版本
    public var hasUpdate: Bool {
        guard let latest = latestVersion else { return false }
        return version != latest
    }
    
    /// 获取版本信息
    public var versionInfo: AppletVersion {
        return AppletVersion(
            current: version,
            latest: latestVersion ?? version,
            hasUpdate: hasUpdate
        )
    }
}

// MARK: - Equatable

extension AppletInfo {
    public static func == (lhs: AppletInfo, rhs: AppletInfo) -> Bool {
        return lhs.id == rhs.id
    }
}

// MARK: - Hashable

extension AppletInfo: Hashable {
    public func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
}

// MARK: - CustomStringConvertible

extension AppletInfo: CustomStringConvertible {
    public var description: String {
        return "AppletInfo(id: \(id), name: \(name), version: \(version), downloaded: \(isDownloaded))"
    }
}
