import 'dart:convert';

/// 存储 API
/// 提供小程序本地数据存储功能
class StorageAPI {
  final Map<String, dynamic> _storage = {};
  final Map<String, dynamic> _syncStorage = {};
  
  /// 设置存储数据
  Future<bool> setStorage({
    required String key,
    required dynamic data,
  }) async {
    try {
      _storage[key] = data;
      _syncStorage[key] = data;
      return true;
    } catch (e) {
      return false;
    }
  }
  
  /// 异步获取存储数据
  Future<dynamic> getStorage(String key) async {
    return _storage[key];
  }
  
  /// 同步获取存储数据
  dynamic getStorageSync(String key) {
    return _syncStorage[key];
  }
  
  /// 获取存储的所有数据
  Future<Map<String, dynamic>> getStorageInfo() async {
    return {
      'keys': _storage.keys.toList(),
      'currentSize': _calculateSize(),
      'limitSize': 10 * 1024 * 1024, // 10MB
    };
  }
  
  /// 移除指定存储数据
  Future<bool> removeStorage(String key) async {
    if (_storage.containsKey(key)) {
      _storage.remove(key);
      _syncStorage.remove(key);
      return true;
    }
    return false;
  }
  
  /// 清空所有存储数据
  Future<bool> clearStorage() async {
    _storage.clear();
    _syncStorage.clear();
    return true;
  }
  
  /// 异步批量设置存储数据
  Future<bool> setStorageBatch(Map<String, dynamic> data) async {
    try {
      _storage.addAll(data);
      _syncStorage.addAll(data);
      return true;
    } catch (e) {
      return false;
    }
  }
  
  /// 异步批量获取存储数据
  Future<Map<String, dynamic>> getStorageBatch(List<String> keys) async {
    final result = <String, dynamic>{};
    for (final key in keys) {
      if (_storage.containsKey(key)) {
        result[key] = _storage[key];
      }
    }
    return result;
  }
  
  int _calculateSize() {
    // 计算存储大小（简化实现）
    var size = 0;
    for (final value in _storage.values) {
      size += jsonEncode(value).length;
    }
    return size;
  }
  
  /// 创建存储键（带前缀）
  String createKey(String key, {String? prefix}) {
    return prefix != null ? '${prefix}_$key' : key;
  }
  
  /// 检查键是否存在
  bool hasKey(String key) {
    return _storage.containsKey(key);
  }
  
  /// 获取所有键
  List<String> getKeys() {
    return _storage.keys.toList();
  }
}

/// 存储配置
class StorageConfig {
  /// 最大存储大小（字节）
  final int maxSize;
  
  /// 存储前缀
  final String? prefix;
  
  /// 存储加密
  final bool encrypt;
  
  /// 存储过期时间（毫秒）
  final int? expiresIn;
  
  const StorageConfig({
    this.maxSize = 10 * 1024 * 1024,
    this.prefix,
    this.encrypt = false,
    this.expiresIn,
  });
}
