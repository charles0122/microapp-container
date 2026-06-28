/// 存储管理器 - 处理小程序本地存储

import 'package:shared_preferences/shared_preferences.dart';
import '../utils/logger.dart';

class StorageManager {
  final Logger _logger = Logger();
  static const String _prefix = 'microapp_';
  late final String _appletId;

  StorageManager(String appletId) {
    _appletId = appletId;
  }

  Future<void> setItem(String key, dynamic value) async {
    _logger.debug('Setting storage item: $key');
    final prefs = await SharedPreferences.getInstance();
    final storageKey = '$_prefix$_appletId:$key';
    
    if (value is String) {
      await prefs.setString(storageKey, value);
    } else if (value is int) {
      await prefs.setInt(storageKey, value);
    } else if (value is bool) {
      await prefs.setBool(storageKey, value);
    } else if (value is double) {
      await prefs.setDouble(storageKey, value);
    } else if (value is List<String>) {
      await prefs.setStringList(storageKey, value);
    } else {
      await prefs.setString(storageKey, value.toString());
    }
  }

  Future<dynamic> getItem(String key) async {
    _logger.debug('Getting storage item: $key');
    final prefs = await SharedPreferences.getInstance();
    final storageKey = '$_prefix$_appletId:$key';
    return prefs.get(storageKey);
  }

  Future<String?> getString(String key) async {
    final prefs = await SharedPreferences.getInstance();
    final storageKey = '$_prefix$_appletId:$key';
    return prefs.getString(storageKey);
  }

  Future<void> removeItem(String key) async {
    _logger.debug('Removing storage item: $key');
    final prefs = await SharedPreferences.getInstance();
    final storageKey = '$_prefix$_appletId:$key';
    await prefs.remove(storageKey);
  }

  Future<void> clear() async {
    _logger.info('Clearing storage for applet: $_appletId');
    final prefs = await SharedPreferences.getInstance();
    final keys = prefs.getKeys();
    final prefix = '$_prefix$_appletId:';
    
    for (final key in keys) {
      if (key.startsWith(prefix)) {
        await prefs.remove(key);
      }
    }
  }

  Future<List<String>> getAllKeys() async {
    final prefs = await SharedPreferences.getInstance();
    final keys = prefs.getKeys();
    final prefix = '$_prefix$_appletId:';
    return keys.where((k) => k.startsWith(prefix)).map((k) => k.substring(prefix.length)).toList();
  }
}
