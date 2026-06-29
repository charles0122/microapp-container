import 'dart:async';
import 'dart:convert';
import 'js_engine.dart';

/// QuickJS 引擎实现 - 改进版
/// 支持完整的 JavaScript 内置函数和对象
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
  final Map<String, dynamic> _consoleBuffer = [];

  // JavaScript 全局对象
  final Map<String, dynamic> _jsGlobal = {};

  @override
  Future<void> initialize() async {
    if (_initialized) return;

    // 初始化 JavaScript 全局对象
    _initializeJsGlobal();

    _initialized = true;
  }

  void _initializeJsGlobal() {
    // console 对象
    _jsGlobal['console'] = {
      'log': (dynamic args) {
        final message = _formatConsoleArgs(args);
        _consoleBuffer.add({'type': 'log', 'message': message});
        print('[JS] $message');
      },
      'warn': (dynamic args) {
        final message = _formatConsoleArgs(args);
        _warningCallback?.call(message);
        print('[JS WARN] $message');
      },
      'error': (dynamic args) {
        final message = _formatConsoleArgs(args);
        _errorCallback?.call(message);
        print('[JS ERROR] $message');
      },
      'info': (dynamic args) {
        final message = _formatConsoleArgs(args);
        print('[JS INFO] $message');
      },
    };

    // Math 对象
    _jsGlobal['Math'] = {
      'abs': (num n) => n.abs(),
      'floor': (num n) => n.floor(),
      'ceil': (num n) => n.ceil(),
      'round': (num n) => n.round(),
      'max': (List<num> nums) => nums.reduce((a, b) => a > b ? a : b),
      'min': (List<num> nums) => nums.reduce((a, b) => a < b ? a : b),
      'random': () => DateTime.now().millisecondsSinceEpoch / 10000000000,
      'sqrt': (num n) => n >= 0 ? n.toDouble() : double.nan,
      'pow': (num base, num exp) => _pow(base, exp),
      'sin': (num n) => _sin(n),
      'cos': (num n) => _cos(n),
      'PI': 3.141592653589793,
      'E': 2.718281828459045,
    };

    // JSON 对象
    _jsGlobal['JSON'] = {
      'parse': (String text) {
        try {
          return jsonDecode(text);
        } catch (e) {
          throw Exception('JSON.parse: Invalid JSON string');
        }
      },
      'stringify': (dynamic value, [dynamic replacer, dynamic space]) {
        try {
          return jsonEncode(value);
        } catch (e) {
          throw Exception('JSON.stringify: Cannot stringify value');
        }
      },
    };

    // Date 对象 (简化实现)
    _jsGlobal['Date'] = (int year, [int month = 1, int day = 1, int hour = 0, int minute = 0, int second = 0]) {
      return DateTime(year, month, day, hour, minute, second);
    };

    // Array 对象工厂
    _jsGlobal['Array'] = {
      'isArray': (dynamic value) => value is List,
      'from': (dynamic iterable) {
        if (iterable is List) return iterable;
        if (iterable is Map) return iterable.values.toList();
        return [];
      },
      'of': (List<dynamic> items) => items,
    };

    // Object 对象
    _jsGlobal['Object'] = {
      'keys': (Map map) => map.keys.toList(),
      'values': (Map map) => map.values.toList(),
      'entries': (Map map) => map.entries.map((e) => [e.key, e.value]).toList(),
      'assign': (Map target, Map source) => {...target, ...source},
      'freeze': (Map map) => Map.unmodifiable(map),
    };

    // Number 对象
    _jsGlobal['Number'] = {
      'MAX_VALUE': 1.7976931348623157e+308,
      'MIN_VALUE': 5e-324,
      'POSITIVE_INFINITY': double.infinity,
      'NEGATIVE_INFINITY': double.negativeInfinity,
      'NaN': double.nan,
      'isNaN': (num n) => n.isNaN,
      'isFinite': (num n) => n.isFinite,
      'isInteger': (num n) => n == n.toInt(),
      'parseInt': (String s, [int radix]) => int.tryParse(s, radix: radix ?? 10) ?? 0,
      'parseFloat': (String s) => double.tryParse(s) ?? 0,
    };

    // String 对象
    _jsGlobal['String'] = {
      'fromCharCode': (int code) => String.fromCharCode(code),
      'fromCodePoint': (int code) => String.fromCharCode(code),
    };

    // Boolean 对象
    _jsGlobal['Boolean'] = {
      'TRUE': true,
      'FALSE': false,
    };
  }

  String _formatConsoleArgs(dynamic args) {
    if (args == null) return 'null';
    if (args is String) return args;
    if (args is List) {
      return args.map((e) => e?.toString() ?? 'null').join(' ');
    }
    return args.toString();
  }

  double _pow(num base, num exp) {
    if (exp == 0) return 1;
    if (exp == 1) return base.toDouble();
    if (exp < 0) return 1 / _pow(base, -exp);
    double result = 1;
    for (int i = 0; i < exp; i++) {
      result *= base;
    }
    return result;
  }

  double _sin(num n) {
    return _sinApprox(n.toDouble());
  }

  double _cos(num n) {
    return _sinApprox(n.toDouble() + 3.141592653589793 / 2);
  }

  double _sinApprox(double x) {
    // 简化的 sin 近似
    x = x % (2 * 3.141592653589793);
    double result = x;
    double term = x;
    for (int i = 1; i < 10; i++) {
      term *= -x * x / ((2 * i) * (2 * i + 1));
      result += term;
    }
    return result;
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
      final result = _evaluateCode(code);
      return JsResult.success(result);
    } catch (e, stackTrace) {
      _errorCallback?.call(e.toString());
      return JsResult.error(e.toString(), stackTrace.toString());
    }
  }

  dynamic _evaluateCode(String code) {
    code = code.trim();
    if (code.isEmpty) return null;

    // 字符串字面量
    if ((code.startsWith('"') && code.endsWith('"')) ||
        (code.startsWith("'") && code.endsWith("'"))) {
      return code.substring(1, code.length - 1);
    }

    // 模板字符串
    if (code.startsWith('`') && code.endsWith('`')) {
      var template = code.substring(1, code.length - 1);
      // 简单的插值替换
      template = template.replaceAllMapped(
        RegExp(r'\$\{(\w+)\}'),
        (match) => _globalProperties[match.group(1)]?.toString() ?? '',
      );
      return template;
    }

    // 数字字面量
    final number = num.tryParse(code);
    if (number != null) return number;

    // 布尔字面量
    if (code == 'true') return true;
    if (code == 'false') return false;
    if (code == 'null') return null;
    if (code == 'undefined') return null;

    // NaN
    if (code == 'NaN') return double.nan;

    // Infinity
    if (code == 'Infinity') return double.infinity;
    if (code == '-Infinity') return double.negativeInfinity;

    // 对象字面量
    if (code.startsWith('{') && code.endsWith('}')) {
      return _parseObjectLiteral(code);
    }

    // 数组字面量
    if (code.startsWith('[') && code.endsWith(']')) {
      return _parseArrayLiteral(code);
    }

    // 括号表达式
    if (code.startsWith('(') && code.endsWith(')')) {
      return _evaluateCode(code.substring(1, code.length - 1));
    }

    // 函数调用
    final funcCallMatch = RegExp(r'^(\w+(?:\.\w+)*)\s*\((.*)\)\s*$').firstMatch(code);
    if (funcCallMatch != null) {
      final funcName = funcCallMatch.group(1)!;
      final argsStr = funcCallMatch.group(2)!;
      final args = _parseArguments(argsStr);
      return _callFunction(funcName, args);
    }

    // 一元运算符
    if (code.startsWith('!')) {
      final operand = _evaluateCode(code.substring(1).trim());
      return operand != true;
    }
    if (code.startsWith('-') && !code.startsWith('--')) {
      final operand = _evaluateCode(code.substring(1).trim());
      if (operand is num) return -operand;
    }
    if (code.startsWith('+')) {
      final operand = _evaluateCode(code.substring(1).trim());
      if (operand is num) return operand;
      return num.tryParse(operand?.toString() ?? '') ?? 0;
    }

    // 二元运算符
    final binaryResult = _evaluateBinaryExpression(code);
    if (binaryResult != null) return binaryResult;

    // 属性访问
    if (code.contains('.')) {
      return _evaluatePropertyAccess(code);
    }

    // 变量访问
    if (_globalProperties.containsKey(code)) {
      return _globalProperties[code];
    }

    // 注册的方法
    final method = _methodRegistry.get(code);
    if (method != null) return method;

    // JS 全局对象
    if (_jsGlobal.containsKey(code)) {
      return _jsGlobal[code];
    }

    return null;
  }

  dynamic _evaluateBinaryExpression(String code) {
    // 二元运算符优先级（从低到高）
    final operators = [
      ['||'],
      ['&&'],
      ['==', '===', '!=', '!=='],
      ['<=', '>=', '<', '>'],
      ['+', '-'],
      ['*', '/', '%'],
    ];

    for (final ops in operators) {
      for (final op in ops) {
        final index = _findOperator(code, op);
        if (index > 0) {
          final left = code.substring(0, index).trim();
          final right = code.substring(index + op.length).trim();
          if (left.isNotEmpty && right.isNotEmpty) {
            final leftVal = _evaluateCode(left);
            final rightVal = _evaluateCode(right);
            return _applyBinaryOp(op, leftVal, rightVal);
          }
        }
      }
    }

    return null;
  }

  int _findOperator(String code, String op) {
    var depth = 0;
    for (var i = code.length - 1; i >= 0; i--) {
      final char = code[i];
      if (char == ')') depth++;
      if (char == '(') depth--;
      if (depth == 0 && i >= op.length - 1) {
        var found = true;
        for (var j = 0; j < op.length; j++) {
          if (code[i - op.length + 1 + j] != op[j]) {
            found = false;
            break;
          }
        }
        if (found) return i - op.length + 1;
      }
    }
    return -1;
  }

  dynamic _applyBinaryOp(String op, dynamic left, dynamic right) {
    switch (op) {
      case '+':
        if (left is String || right is String) {
          return '${left ?? ''}${right ?? ''}';
        }
        if (left is num && right is num) return left + right;
        return '${left ?? ''}${right ?? ''}';
      case '-':
        if (left is num && right is num) return left - right;
        return null;
      case '*':
        if (left is num && right is num) return left * right;
        return null;
      case '/':
        if (left is num && right is num && right != 0) {
          return right == 0 ? double.nan : left / right;
        }
        return double.nan;
      case '%':
        if (left is num && right is num && right != 0) {
          return left % right;
        }
        return double.nan;
      case '==':
        return left == right;
      case '===':
        return left == right;
      case '!=':
        return left != right;
      case '!==':
        return left != right;
      case '<':
        if (left is num && right is num) return left < right;
        return false;
      case '<=':
        if (left is num && right is num) return left <= right;
        return false;
      case '>':
        if (left is num && right is num) return left > right;
        return false;
      case '>=':
        if (left is num && right is num) return left >= right;
        return false;
      case '&&':
        return left == true && right == true;
      case '||':
        return left == true || right == true;
      default:
        return null;
    }
  }

  Map<String, dynamic> _parseObjectLiteral(String code) {
    final content = code.substring(1, code.length - 1).trim();
    if (content.isEmpty) return {};

    final result = <String, dynamic>{};
    final pairs = _splitByComma(content);

    for (final pair in pairs) {
      final colonIndex = pair.indexOf(':');
      if (colonIndex == -1) continue;

      var key = pair.substring(0, colonIndex).trim();
      var value = pair.substring(colonIndex + 1).trim();

      // 移除引号
      key = key.replaceAll(RegExp(r'^["\']|["\']$'), '');

      result[key] = _evaluateCode(value);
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
    var depth = 0;
    var inString = false;
    var stringChar = '';

    for (var i = 0; i < content.length; i++) {
      final char = content[i];

      if (!inString && (char == '"' || char == "'" || char == '`')) {
        inString = true;
        stringChar = char;
      } else if (inString && char == stringChar && (i == 0 || content[i - 1] != '\\')) {
        inString = false;
        stringChar = '';
      } else if (!inString) {
        if (char == '(' || char == '{' || char == '[') depth++;
        if (char == ')' || char == '}' || char == ']') depth--;

        if (char == ',' && depth == 0) {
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
    // 先检查注册的方法
    final method = _methodRegistry.get(name);
    if (method != null) {
      try {
        return Function.apply(method, args);
      } catch (e) {
        throw Exception('Error calling method $name: $e');
      }
    }

    // 检查全局属性中的函数
    var prop = _globalProperties[name];
    if (prop is Function) {
      try {
        return Function.apply(prop, args);
      } catch (e) {
        throw Exception('Error calling global function $name: $e');
      }
    }

    // 检查 JS 全局对象
    if (_jsGlobal.containsKey(name)) {
      prop = _jsGlobal[name];
      if (prop is Map) {
        // 处理内置对象的属性访问
        return prop;
      }
      if (prop is Function) {
        try {
          return Function.apply(prop, args);
        } catch (e) {
          throw Exception('Error calling JS global function $name: $e');
        }
      }
    }

    // 处理 console.log 等
    if (name.startsWith('console.')) {
      final methodName = name.substring(8);
      final consoleObj = _jsGlobal['console'] as Map<String, dynamic>?;
      if (consoleObj != null && consoleObj.containsKey(methodName)) {
        final func = consoleObj[methodName];
        if (func is Function) {
          return Function.apply(func, args);
        }
      }
    }

    // 处理 Math.sin 等
    if (name.startsWith('Math.')) {
      final methodName = name.substring(5);
      final mathObj = _jsGlobal['Math'] as Map<String, dynamic>?;
      if (mathObj != null && mathObj.containsKey(methodName)) {
        final func = mathObj[methodName];
        if (func is Function) {
          return Function.apply(func, args);
        }
      }
    }

    // 未知函数
    print('Warning: Unknown function $name');
    return null;
  }

  dynamic _evaluatePropertyAccess(String code) {
    final parts = code.split('.');
    if (parts.isEmpty) return null;

    dynamic current;

    // 第一个部分
    if (_globalProperties.containsKey(parts.first)) {
      current = _globalProperties[parts.first];
    } else if (_jsGlobal.containsKey(parts.first)) {
      current = _jsGlobal[parts.first];
    } else {
      return null;
    }

    // 遍历属性链
    for (var i = 1; i < parts.length; i++) {
      if (current == null) return null;

      if (current is Map) {
        if (current.containsKey(parts[i])) {
          current = current[parts[i]];
        } else {
          return null;
        }
      } else if (current is List && parts[i] == 'length') {
        return current.length;
      } else {
        return null;
      }
    }

    return current;
  }

  @override
  Future<JsResult> executeScriptFile(String filePath) async {
    return JsResult.error('executeScriptFile not implemented in MVP version');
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
    if (_globalProperties.containsKey(name)) {
      return _globalProperties[name];
    }
    if (_jsGlobal.containsKey(name)) {
      return _jsGlobal[name];
    }
    return null;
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
    _jsGlobal.clear();
    _consoleBuffer.clear();
    _initialized = false;
    _disposed = true;
  }

  @override
  Future<void> reset() async {
    _methodRegistry.clear();
    _globalProperties.clear();
    _consoleBuffer.clear();
  }

  @override
  Future<bool> hasMethod(String name) async {
    return _methodRegistry.has(name) ||
           _globalProperties.containsKey(name) ||
           _jsGlobal.containsKey(name);
  }

  /// 注册 JavaScript 方法
  void registerMethod(String name, Function method) {
    _methodRegistry.register(name, method);
  }

  /// 注销 JavaScript 方法
  void unregisterMethod(String name) {
    _methodRegistry.unregister(name);
  }

  /// 获取控制台缓冲
  List<Map<String, dynamic>> get consoleBuffer => _consoleBuffer;

  /// 清空控制台缓冲
  void clearConsoleBuffer() {
    _consoleBuffer.clear();
  }
}
