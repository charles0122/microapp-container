/// 日志工具类

import '../core/config.dart';

class Logger {
  static final Logger _instance = Logger._internal();
  factory Logger() => _instance;
  Logger._internal();

  static Logger getInstance() => _instance;

  LogLevel _level = LogLevel.info;

  void setLevel(LogLevel level) {
    _level = level;
  }

  void error(String message, [Object? error, StackTrace? stackTrace]) {
    if (_level.index <= LogLevel.error.index) {
      print('[ERROR] $message');
      if (error != null) print('  Error: $error');
      if (stackTrace != null) print('  StackTrace: $stackTrace');
    }
  }

  void warn(String message) {
    if (_level.index <= LogLevel.warn.index) {
      print('[WARN] $message');
    }
  }

  void info(String message) {
    if (_level.index <= LogLevel.info.index) {
      print('[INFO] $message');
    }
  }

  void debug(String message) {
    if (_level.index <= LogLevel.debug.index) {
      print('[DEBUG] $message');
    }
  }
}
