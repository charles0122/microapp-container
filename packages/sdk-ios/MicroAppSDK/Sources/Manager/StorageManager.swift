import Foundation

/// 存储管理器 - 以 appletId 为命名空间隔离小程序数据
final class StorageManager {
    
    /// 存储数据缓存
    private var storageCache: [String: [String: Any]] = [:]
    
    /// 当前小程序ID
    private var currentAppletId: String?
    
    /// 存储变更通知
    static let storageDidChangeNotification = Notification.Name("StorageManagerDidChange")
    
    init() {
        Logger.log("StorageManager initialized", level: .debug)
    }
    
    // MARK: - 上下文管理
    
    /// 设置当前小程序ID
    func setCurrentAppletId(_ appletId: String?) {
        currentAppletId = appletId
        
        if let appletId = appletId {
            loadStorage(for: appletId)
        }
    }
    
    /// 获取当前小程序ID
    func getCurrentAppletId() -> String? {
        return currentAppletId
    }
    
    // MARK: - 基本操作
    
    /// 设置值
    func set(_ value: Any, forKey key: String, appletId: String? = nil) throws {
        let targetAppletId = appletId ?? currentAppletId ?? "default"
        
        if storageCache[targetAppletId] == nil {
            storageCache[targetAppletId] = [:]
        }
        
        storageCache[targetAppletId]?[key] = value
        
        // 发送变更通知
        NotificationCenter.default.post(
            name: Self.storageDidChangeNotification,
            object: nil,
            userInfo: ["appletId": targetAppletId, "key": key]
        )
        
        Logger.log("Storage set: \(key) for applet: \(targetAppletId)", level: .debug)
    }
    
    /// 获取值
    func get<T>(_ key: String, appletId: String? = nil) throws -> T {
        let targetAppletId = appletId ?? currentAppletId ?? "default"
        
        guard let appletStorage = storageCache[targetAppletId],
              let value = appletStorage[key] else {
            throw StorageError.keyNotFound(key)
        }
        
        guard let typedValue = value as? T else {
            throw StorageError.typeMismatch(expected: T.self, actual: type(of: value))
        }
        
        return typedValue
    }
    
    /// 移除值
    func remove(_ key: String, appletId: String? = nil) throws {
        let targetAppletId = appletId ?? currentAppletId ?? "default"
        
        guard var appletStorage = storageCache[targetAppletId] else {
            throw StorageError.keyNotFound(key)
        }
        
        appletStorage.removeValue(forKey: key)
        storageCache[targetAppletId] = appletStorage
        
        NotificationCenter.default.post(
            name: Self.storageDidChangeNotification,
            object: nil,
            userInfo: ["appletId": targetAppletId, "key": key, "action": "remove"]
        )
        
        Logger.log("Storage removed: \(key) for applet: \(targetAppletId)", level: .debug)
    }
    
    /// 清除所有值
    func clearAll(appletId: String? = nil) throws {
        let targetAppletId = appletId ?? currentAppletId ?? "default"
        
        storageCache.removeValue(forKey: targetAppletId)
        
        NotificationCenter.default.post(
            name: Self.storageDidChangeNotification,
            object: nil,
            userInfo: ["appletId": targetAppletId, "action": "clearAll"]
        )
        
        Logger.log("Storage cleared for applet: \(targetAppletId)", level: .debug)
    }
    
    // MARK: - 批量操作
    
    /// 设置多个值
    func setMultiple(_ values: [String: Any], appletId: String? = nil) throws {
        let targetAppletId = appletId ?? currentAppletId ?? "default"
        
        if storageCache[targetAppletId] == nil {
            storageCache[targetAppletId] = [:]
        }
        
        storageCache[targetAppletId]?.merge(values) { _, new in new }
        
        NotificationCenter.default.post(
            name: Self.storageDidChangeNotification,
            object: nil,
            userInfo: ["appletId": targetAppletId, "action": "setMultiple"]
        )
    }
    
    /// 获取所有键值对
    func getAll(appletId: String? = nil) -> [String: Any] {
        let targetAppletId = appletId ?? currentAppletId ?? "default"
        return storageCache[targetAppletId] ?? [:]
    }
    
    /// 获取所有键
    func getAllKeys(appletId: String? = nil) -> [String] {
        let targetAppletId = appletId ?? currentAppletId ?? "default"
        return Array(storageCache[targetAppletId]?.keys ?? [])
    }
    
    // MARK: - Storage Info
    
    /// 获取存储信息
    func getStorageInfo(appletId: String? = nil) -> StorageInfo {
        let targetAppletId = appletId ?? currentAppletId ?? "default"
        let keys = getAllKeys(appletId: targetAppletId)
        
        // 计算大小（估算）
        var size: Int = 0
        if let data = try? JSONSerialization.data(withJSONObject: storageCache[targetAppletId] ?? [:]) {
            size = data.count
        }
        
        return StorageInfo(
            keys: keys,
            currentSize: size,
            limitSize: 10 * 1024 * 1024 // 10MB limit
        )
    }
    
    // MARK: - 持久化
    
    /// 同步到磁盘
    func syncToDisk(_ appletId: String? = nil) {
        let targetAppletId = appletId ?? currentAppletId ?? "default"
        
        guard let storage = storageCache[targetAppletId] else { return }
        
        do {
            let data = try JSONSerialization.data(withJSONObject: storage)
            UserDefaults.standard.set(data, forKey: storageKey(for: targetAppletId))
            Logger.log("Storage synced to disk for applet: \(targetAppletId)", level: .debug)
        } catch {
            Logger.log("Storage sync failed: \(error.localizedDescription)", level: .error)
        }
    }
    
    /// 从磁盘加载
    private func loadStorage(for appletId: String) {
        let key = storageKey(for: appletId)
        
        guard let data = UserDefaults.standard.data(forKey: key) else {
            return
        }
        
        do {
            let storage = try JSONSerialization.jsonObject(with: data) as? [String: Any] ?? [:]
            storageCache[appletId] = storage
            Logger.log("Storage loaded from disk for applet: \(appletId)", level: .debug)
        } catch {
            Logger.log("Storage load failed: \(error.localizedDescription)", level: .error)
        }
    }
    
    /// 生成存储键
    private func storageKey(for appletId: String) -> String {
        return "MicroAppSDK.Storage.\(appletId)"
    }
    
    // MARK: - 类型安全的方法
    
    /// 设置字符串
    func setString(_ value: String, forKey key: String, appletId: String? = nil) throws {
        try set(value, forKey: key, appletId: appletId)
    }
    
    /// 获取字符串
    func getString(_ key: String, appletId: String? = nil) throws -> String {
        return try get(key, appletId: appletId)
    }
    
    /// 设置整数
    func setInt(_ value: Int, forKey key: String, appletId: String? = nil) throws {
        try set(value, forKey: key, appletId: appletId)
    }
    
    /// 获取整数
    func getInt(_ key: String, appletId: String? = nil) throws -> Int {
        return try get(key, appletId: appletId)
    }
    
    /// 设置布尔值
    func setBool(_ value: Bool, forKey key: String, appletId: String? = nil) throws {
        try set(value, forKey: key, appletId: appletId)
    }
    
    /// 获取布尔值
    func getBool(_ key: String, appletId: String? = nil) throws -> Bool {
        return try get(key, appletId: appletId)
    }
    
    /// 设置双精度浮点数
    func setDouble(_ value: Double, forKey key: String, appletId: String? = nil) throws {
        try set(value, forKey: key, appletId: appletId)
    }
    
    /// 获取双精度浮点数
    func getDouble(_ key: String, appletId: String? = nil) throws -> Double {
        return try get(key, appletId: appletId)
    }
    
    /// 设置数据
    func setData(_ value: Data, forKey key: String, appletId: String? = nil) throws {
        try set(value, forKey: key, appletId: appletId)
    }
    
    /// 获取数据
    func getData(_ key: String, appletId: String? = nil) throws -> Data {
        return try get(key, appletId: appletId)
    }
    
    /// 设置字典
    func setDictionary(_ value: [String: Any], forKey key: String, appletId: String? = nil) throws {
        try set(value, forKey: key, appletId: appletId)
    }
    
    /// 获取字典
    func getDictionary(_ key: String, appletId: String? = nil) throws -> [String: Any] {
        return try get(key, appletId: appletId)
    }
    
    /// 设置数组
    func setArray(_ value: [Any], forKey key: String, appletId: String? = nil) throws {
        try set(value, forKey: key, appletId: appletId)
    }
    
    /// 获取数组
    func getArray(_ key: String, appletId: String? = nil) throws -> [Any] {
        return try get(key, appletId: appletId)
    }
}

// MARK: - Storage Error

enum StorageError: LocalizedError {
    case keyNotFound(String)
    case typeMismatch(expected: Any.Type, actual: Any.Type)
    case encodingFailed
    case decodingFailed
    
    var errorDescription: String? {
        switch self {
        case .keyNotFound(let key):
            return "Key not found: \(key)"
        case .typeMismatch(let expected, let actual):
            return "Type mismatch: expected \(expected), got \(actual)"
        case .encodingFailed:
            return "Failed to encode value"
        case .decodingFailed:
            return "Failed to decode value"
        }
    }
}
