import Foundation

/// 小程序版本信息
public struct AppletVersion: Codable {
    
    /// 当前版本
    public let current: String
    
    /// 最新版本
    public let latest: String
    
    /// 是否有更新
    public let hasUpdate: Bool
    
    /// 版本说明
    public var releaseNotes: String?
    
    /// 发布时间
    public var releaseDate: Date?
    
    /// 更新类型
    public var updateType: UpdateType?
    
    /// 强制更新
    public var forceUpdate: Bool
    
    /// 安装包大小（字节）
    public var packageSize: Int64?
    
    /// 最小支持版本
    public var minSupportedVersion: String?
    
    public init(current: String, latest: String, hasUpdate: Bool) {
        self.current = current
        self.latest = latest
        self.hasUpdate = hasUpdate
        self.forceUpdate = false
    }
    
    /// 更新类型枚举
    public enum UpdateType: String, Codable {
        case major // 重大更新
        case minor // 功能更新
        case patch // 修复更新
        case hotfix // 热修复
    }
    
    /// 获取版本比较结果
    public func compare(_ other: String) -> VersionCompareResult {
        return versionCompare(current, other)
    }
    
    /// 格式化包大小
    public var formattedPackageSize: String? {
        guard let size = packageSize else { return nil }
        return ByteCountFormatter.string(fromByteCount: size, countStyle: .file)
    }
    
    /// 获取版本差异描述
    public var versionDiffDescription: String {
        if !hasUpdate {
            return "当前已是最新版本"
        }
        
        let diff = versionCompare(current, latest)
        switch diff {
        case .greater:
            return "当前版本高于最新版本"
        case .equal:
            return "当前已是最新版本"
        case .less:
            if forceUpdate {
                return "发现新版本，必须更新"
            }
            return "发现新版本: v\(latest)"
        }
    }
}

// MARK: - Version Compare

public enum VersionCompareResult {
    case greater  // 当前版本大于比较版本
    case equal     // 当前版本等于比较版本
    case less      // 当前版本小于比较版本
}

/// 版本比较函数
func versionCompare(_ v1: String, _ v2: String) -> VersionCompareResult {
    let v1Parts = v1.split(separator: ".").compactMap { Int($0) }
    let v2Parts = v2.split(separator: ".").compactMap { Int($0) }
    
    let maxCount = max(v1Parts.count, v2Parts.count)
    
    for i in 0..<maxCount {
        let p1 = i < v1Parts.count ? v1Parts[i] : 0
        let p2 = i < v2Parts.count ? v2Parts[i] : 0
        
        if p1 > p2 {
            return .greater
        } else if p1 < p2 {
            return .less
        }
    }
    
    return .equal
}

// MARK: - CustomStringConvertible

extension AppletVersion: CustomStringConvertible {
    public var description: String {
        return "AppletVersion(current: \(current), latest: \(latest), hasUpdate: \(hasUpdate))"
    }
}
