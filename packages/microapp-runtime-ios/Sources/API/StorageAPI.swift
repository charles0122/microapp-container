import Foundation

/// 存储 API
public class StorageAPI: RuntimeAPI {
    
    private weak var runtime: MicroAppRuntime?
    
    public init() {}
    
    public func register(in runtime: MicroAppRuntime) {
        self.runtime = runtime
        setupStorage()
    }
    
    private func setupStorage() {
        // 存储 API 已集成到 JS 引擎
    }
}

/// 存储管理器
public class MpStorage {
    
    public static let shared = MpStorage()
    
    private let userDefaults = UserDefaults.standard
    private let prefix = "microapp_storage_"
    
    private init() {}
    
    /// 设置数据
    public func set(_ value: Any, forKey key: String) {
        let prefixedKey = prefix + key
        
        if let data = try? JSONSerialization.data(withJSONObject: value) {
            userDefaults.set(data, forKey: prefixedKey)
        } else {
            userDefaults.set(value, forKey: prefixedKey)
        }
    }
    
    /// 获取数据
    public func get(_ key: String) -> Any? {
        let prefixedKey = prefix + key
        return userDefaults.object(forKey: prefixedKey)
    }
    
    /// 获取字符串
    public func getString(_ key: String) -> String? {
        return get(key) as? String
    }
    
    /// 获取数字
    public func getNumber(_ key: String) -> NSNumber? {
        return get(key) as? NSNumber
    }
    
    /// 获取布尔值
    public func getBool(_ key: String) -> Bool {
        return userDefaults.bool(forKey: prefix + key)
    }
    
    /// 获取对象
    public func getObject<T>(_ key: String, type: T.Type) -> T? {
        guard let data = userDefaults.data(forKey: prefix + key),
              let object = try? JSONSerialization.jsonObject(with: data) as? T else {
            return nil
        }
        return object
    }
    
    /// 删除数据
    public func remove(_ key: String) {
        userDefaults.removeObject(forKey: prefix + key)
    }
    
    /// 清空所有数据
    public func clear() {
        let allKeys = userDefaults.dictionaryRepresentation().keys
        for key in allKeys where key.hasPrefix(prefix) {
            userDefaults.removeObject(forKey: key)
        }
    }
    
    /// 获取所有键
    public func getAllKeys() -> [String] {
        let allKeys = userDefaults.dictionaryRepresentation().keys
        return allKeys
            .filter { $0.hasPrefix(prefix) }
            .map { String($0.dropFirst(prefix.count)) }
    }
    
    /// 同步保存
    public func synchronize() {
        userDefaults.synchronize()
    }
}
