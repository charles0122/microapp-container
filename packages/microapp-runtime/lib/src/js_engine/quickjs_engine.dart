import 'dart:async';
import 'js_engine.dart';

/// QuickJS 引擎实现
/// 注意：这是一个基于 JavaScript 评估的简单实现
/// 实际项目中应该集成真正的 QuickJS 引擎
class QuickJsEngine implements JsEngine {
  @override
  String get name => 'QuickJS';
  
  @override
  String get version => '1.0.0';
  
  @override
  bool get isInitialized => _initialized;
  
  bool _initialized = false;
  bool _disposed = false;
  
  void Function(String warning)? _warningCallback;
  void Function(String error)? _errorCallback;
  
  final JsMethodRegistry _methodRegistry = JsMethodRegistry();
  final Map<String, dynamic> _globalProperties = {};
  
  @override
  Future<void> initialize() async {
    if (_initialized) return;
    
    // 初始化 QuickJS 环境
    // 在实际实现中，这里会初始化 QuickJS 虚拟机
    _initialized = true;
  }
  
  @override
  Future<JsResult> evaluate(String code, {String? sourceName}) async {
    if (!_initialized) {
      return JsResult.error('Engine not initialized');
    }
    
    if (_disposed) {
      return JsResult.error('Engine disposed');
    }
    
    try {
      // 在实际实现中，这里会执行 JavaScript 代码
      // 目前使用简单的评估逻辑
      final result = _evaluateCode(code);
      return JsResult.success(result);
    } catch (e, stackTrace) {
      _errorCallback?.call(e.toString());
      return JsResult.error(e.toString(), stackTrace.toString());
    }
  }
  
  dynamic _evaluateCode(String code) {
    // 简单的代码评估
    // 实际应该使用 QuickJS 虚拟机
    
    // 检查是否是简单表达式
    code = code.trim();
    
    // 空代码
    if (code.isEmpty) return null;
    
    // 字符串字面量
    if ((code.startsWith('"') && code.endsWith('"')) ||
        (code.startsWith("'") && code.endsWith("'"))) {
      return code.substring(1, code.length - 1);
    }
    
    // 数字字面量
    final number = num.tryParse(code);
    if (number != null) return number;
    
    // 布尔字面量
    if (code == 'true') return true;
    if (code == 'false') return false;
    if (code == 'null') return null;
    if (code == 'undefined') return null;
    
    // 对象字面量
    if (code.startsWith('{') && code.endsWith('}')) {
      return _parseObjectLiteral(code);
    }
    
    // 数组字面量
    if (code.startsWith('[') && code.endsWith(']')) {
      return _parseArrayLiteral(code);
    }
    
    // 函数调用
    final funcCallMatch = RegExp(r'^(\w+)\((.*)\)$').firstMatch(code);
    if (funcCallMatch != null) {
      final funcName = funcCallMatch.group(1)!;
      final argsStr = funcCallMatch.group(2)!;
      final args = _parseArguments(argsStr);
      return _callFunction(funcName, args);
    }
    
    // 属性访问
    if (code.contains('.')) {
      return _evaluatePropertyAccess(code);
    }
    
    // 变量访问
    return _globalProperties[code] ?? _methodRegistry.get(code);
  }
  
  Map<String, dynamic> _parseObjectLiteral(String code) {
    // 简单的对象解析
    final content = code.substring(1, code.length - 1).trim();
    if (content.isEmpty) return {};
    
    final result = <String, dynamic>{};
    final pairs = _splitByComma(content);
    
    for (final pair in pairs) {
      final colonIndex = pair.indexOf(':');
      if (colonIndex == -1) continue;
      
      final key = pair.substring(0, colonIndex).trim();
      final value = pair.substring(colonIndex + 1).trim();
      
      // 移除引号
      final cleanKey = key.replaceAll(RegExp(r'^["\']|["\']$'), '');
      result[cleanKey] = _evaluateCode(value);
    }
    
    return result;
  }
  
  List<dynamic> _parseArrayLiteral(String code) {
    final content = code.substring(1, code.length - 1).trim();
    if (content.isEmpty) return [];
    
    final elements = _splitByComma(content);
    return elements.map((e) => _evaluateCode(e.trim())).toList();
  }
  
  List<String> _splitByComma(String content) {
    final result = <String>[];
    var current = StringBuffer();
    var braceCount = 0;
    var bracketCount = 0;
    var inString = false;
    var stringChar = '';
    
    for (var i = 0; i < content.length; i++) {
      final char = content[i];
      
      if (!inString && (char == '"' || char == "'")) {
        inString = true;
        stringChar = char;
        current.write(char);
      } else if (inString && char == stringChar) {
        inString = false;
        stringChar = '';
        current.write(char);
      } else if (!inString) {
        if (char == '{') braceCount++;
        if (char == '}') braceCount--;
        if (char == '[') bracketCount++;
        if (char == ']') bracketCount--;
        
        if (char == ',' && braceCount == 0 && bracketCount == 0) {
          result.add(current.toString());
          current = StringBuffer();
        } else {
          current.write(char);
        }
      } else {
        current.write(char);
      }
    }
    
    if (current.isNotEmpty) {
      result.add(current.toString());
    }
    
    return result;
  }
  
  List<dynamic> _parseArguments(String argsStr) {
    if (argsStr.trim().isEmpty) return [];
    return _splitByComma(argsStr)
        .map((s) => _evaluateCode(s.trim()))
        .toList();
  }
  
  dynamic _callFunction(String name, List<dynamic> args) {
    // 检查注册的方法
    final method = _methodRegistry.get(name);
    if (method != null) {
      return Function.apply(method, args);
    }
    
    // 检查全局属性中的函数
    final prop = _globalProperties[name];
    if (prop is Function) {
      return Function.apply(prop, args);
    }
    
    // 预定义的全局函数
    switch (name) {
      case 'console.log':
        return args.join(' ');
      case 'console.warn':
        _warningCallback?.call(args.join(' '));
        return null;
      case 'console.error':
        _errorCallback?.call(args.join(' '));
        return null;
      case 'parseInt':
        return int.tryParse(args.first?.toString() ?? '');
      case 'parseFloat':
        return double.tryParse(args.first?.toString() ?? '');
      case 'isNaN':
        return args.first is! num;
      case 'isFinite':
        return args.first is num;
      case 'String':
        return args.first?.toString() ?? '';
      case 'Number':
        return num.tryParse(args.first?.toString() ?? '') ?? 0;
      case 'Boolean':
        return args.first != null && args.first != false && args.first != 0 && args.first != '';
      case 'JSON.parse':
        // 简单的 JSON 解析
        try {
          return _parseJson(args.first as String);
        } catch (e) {
          throw FormatException('Invalid JSON: $e');
        }
      case 'JSON.stringify':
        return _stringifyJson(args.first);
      default:
        return null;
    }
  }
  
  dynamic _evaluatePropertyAccess(String code) {
    final parts = code.split('.');
    dynamic current = _globalProperties[parts.first];
    
    for (var i = 1; i < parts.length; i++) {
      if (current == null) return null;
      current = current[parts[i]];
    }
    
    return current;
  }
  
  dynamic _parseJson(String json) {
    // 简单的 JSON 解析实现
    return _evaluateCode(json);
  }
  
  String _stringifyJson(dynamic value) {
    if (value == null) return 'null';
    if (value is bool) return value.toString();
    if (value is num) return value.toString();
    if (value is String) return '"$value"';
    if (value is List) {
      return '[${value.map(_stringifyJson).join(',')}]';
    }
    if (value is Map) {
      final pairs = value.entries.map((e) => '"${e.key}":${_stringifyJson(e.value)}');
      return '{${pairs.join(',')}}';
    }
    return value.toString();
  }
  
  @override
  Future<JsResult> executeScriptFile(String filePath) async {
    // 在实际实现中，这里会读取并执行文件
    return JsResult.error('executeScriptFile not implemented');
  }
  
  @override
  Future<JsResult> callMethod(String name, [List<dynamic>? args]) async {
    return _methodRegistry.call(name, args);
  }
  
  @override
  Future<void> setGlobalProperty(String name, dynamic value) async {
    _globalProperties[name] = value;
  }
  
  @override
  Future<dynamic> getGlobalProperty(String name) async {
    return _globalProperties[name];
  }
  
  @override
  void setWarningCallback(void Function(String warning) callback) {
    _warningCallback = callback;
  }
  
  @override
  void setErrorCallback(void Function(String error) callback) {
    _errorCallback = callback;
  }
  
  @override
  Future<void> dispose() async {
    if (_disposed) return;
    
    _methodRegistry.clear();
    _globalProperties.clear();
    _initialized = false;
    _disposed = true;
  }
  
  @override
  Future<void> reset() async {
    _methodRegistry.clear();
    _globalProperties.clear();
  }
  
  @override
  Future<bool> hasMethod(String name) async {
    return _methodRegistry.has(name) || _globalProperties.containsKey(name);
  }
  
  /// 注册 JavaScript 方法
  void registerMethod(String name, Function method) {
    _methodRegistry.register(name, method);
  }
  
  /// 注销 JavaScript 方法
  void unregisterMethod(String name) {
    _methodRegistry.unregister(name);
  }
}
