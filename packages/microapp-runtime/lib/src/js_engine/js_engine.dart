import 'dart:async';

/// JS 引擎接口
/// 定义 JavaScript 引擎需要实现的方法
abstract class JsEngine {
  /// 引擎名称
  String get name;
  
  /// 引擎版本
  String get version;
  
  /// 是否已初始化
  bool get isInitialized;
  
  /// 初始化引擎
  Future<void> initialize();
  
  /// 执行 JavaScript 代码
  Future<JsResult> evaluate(String code, {String? sourceName});
  
  /// 执行 JavaScript 文件
  Future<JsResult> executeScriptFile(String filePath);
  
  /// 调用 JavaScript 方法
  Future<JsResult> callMethod(String name, [List<dynamic>? args]);
  
  /// 设置全局属性
  Future<void> setGlobalProperty(String name, dynamic value);
  
  /// 获取全局属性
  Future<dynamic> getGlobalProperty(String name);
  
  /// 设置警告回调
  void setWarningCallback(void Function(String warning) callback);
  
  /// 设置错误回调
  void setErrorCallback(void Function(String error) callback);
  
  /// 清理资源
  Future<void> dispose();
  
  /// 重置引擎状态
  Future<void> reset();
  
  /// 检查方法是否存在
  Future<bool> hasMethod(String name);
}

/// JS 执行结果
class JsResult {
  /// 是否成功
  final bool success;
  
  /// 返回值
  final dynamic value;
  
  /// 错误信息
  final String? error;
  
  /// 错误堆栈
  final String? stackTrace;
  
  const JsResult({
    required this.success,
    this.value,
    this.error,
    this.stackTrace,
  });
  
  factory JsResult.success(dynamic value) {
    return JsResult(success: true, value: value);
  }
  
  factory JsResult.error(String error, [String? stackTrace]) {
    return JsResult(
      success: false,
      error: error,
      stackTrace: stackTrace,
    );
  }
  
  @override
  String toString() {
    if (success) {
      return 'JsResult.success($value)';
    }
    return 'JsResult.error($error, $stackTrace)';
  }
}

/// JavaScript 方法注册表
class JsMethodRegistry {
  final Map<String, Function> _methods = {};
  
  /// 注册方法
  void register(String name, Function method) {
    _methods[name] = method;
  }
  
  /// 注销方法
  void unregister(String name) {
    _methods.remove(name);
  }
  
  /// 获取方法
  Function? get(String name) {
    return _methods[name];
  }
  
  /// 检查方法是否存在
  bool has(String name) {
    return _methods.containsKey(name);
  }
  
  /// 调用方法
  Future<JsResult> call(String name, [List<dynamic>? args]) async {
    final method = _methods[name];
    if (method == null) {
      return JsResult.error('Method not found: $name');
    }
    
    try {
      final result = Function.apply(method, args ?? []);
      if (result is Future) {
        final awaited = await result;
        return JsResult.success(awaited);
      }
      return JsResult.success(result);
    } catch (e, stackTrace) {
      return JsResult.error(e.toString(), stackTrace.toString());
    }
  }
  
  /// 获取所有已注册的方法名
  List<String> get registeredMethods => _methods.keys.toList();
  
  /// 清空所有方法
  void clear() {
    _methods.clear();
  }
}

/// JavaScript 上下文
class JsContext {
  final String id;
  final JsEngine engine;
  final JsMethodRegistry methods = JsMethodRegistry();
  final Map<String, dynamic> globalProperties = {};
  
  JsContext({
    required this.id,
    required this.engine,
  });
  
  /// 初始化上下文
  Future<void> initialize() async {
    await engine.initialize();
  }
  
  /// 执行代码
  Future<JsResult> evaluate(String code) {
    return engine.evaluate(code);
  }
  
  /// 调用方法
  Future<JsResult> callMethod(String name, [List<dynamic>? args]) async {
    // 先检查注册的方法
    if (methods.has(name)) {
      return methods.call(name, args);
    }
    // 然后检查引擎内置方法
    return engine.callMethod(name, args);
  }
  
  /// 设置全局属性
  Future<void> setGlobalProperty(String name, dynamic value) async {
    globalProperties[name] = value;
    await engine.setGlobalProperty(name, value);
  }
  
  /// 获取全局属性
  Future<dynamic> getGlobalProperty(String name) async {
    if (globalProperties.containsKey(name)) {
      return globalProperties[name];
    }
    return engine.getGlobalProperty(name);
  }
  
  /// 清理上下文
  Future<void> dispose() async {
    methods.clear();
    globalProperties.clear();
    await engine.dispose();
  }
}
