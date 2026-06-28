import 'dart:math';

/// 数据绑定引擎
/// 负责处理 WXML 中的数据绑定表达式
class DataBinding {
  final Map<String, dynamic> _scope;
  final Map<String, dynamic> _globalScope;
  
  DataBinding({
    Map<String, dynamic>? scope,
    Map<String, dynamic>? globalScope,
  }) : _scope = scope ?? {},
       _globalScope = globalScope ?? {};
  
  /// 编译表达式为可执行函数
  Function(dynamic scope) compileExpression(String expression) {
    return ExpressionCompiler.compile(expression);
  }
  
  /// 解析双花括号表达式
  String parseInterpolation(String text) {
    if (!text.contains('{{') || !text.contains('}}')) {
      return text;
    }
    
    return text.replaceAllMapped(
      RegExp(r'\{\{([^}]+)\}\}'),
      (match) {
        final expression = match.group(1)!.trim();
        final result = evaluate(expression);
        return result?.toString() ?? '';
      },
    );
  }
  
  /// 提取所有数据依赖
  Set<String> extractDependencies(String expression) {
    final dependencies = <String>{};
    
    // 提取点号访问的属性
    final dotPattern = RegExp(r'(\w+)\.\w+');
    for (final match in dotPattern.allMatches(expression)) {
      dependencies.add(match.group(1)!);
    }
    
    // 提取数组访问
    final arrayPattern = RegExp(r'(\w+)\[[^\]]+\]');
    for (final match in arrayPattern.allMatches(expression)) {
      dependencies.add(match.group(1)!);
    }
    
    // 提取简单变量
    final varPattern = RegExp(r'\b([a-zA-Z_]\w*)\b');
    for (final match in varPattern.allMatches(expression)) {
      final varName = match.group(1)!;
      // 排除关键字和函数名
      if (!_keywords.contains(varName) && !_builtInFunctions.contains(varName)) {
        dependencies.add(varName);
      }
    }
    
    return dependencies;
  }
  
  /// 格式化值用于显示
  String formatValue(dynamic value) {
    if (value == null) return '';
    if (value is String) return value;
    if (value is num) return value.toString();
    if (value is bool) return value.toString();
    if (value is List) return value.join(',');
    if (value is Map) return value.toString();
    return value.toString();
  }
  
  /// 评估表达式
  dynamic evaluate(String expression, [Map<String, dynamic>? scope]) {
    scope ??= _scope;
    
    final compiler = ExpressionCompiler();
    try {
      final fn = compiler.compile(expression);
      return fn(scope);
    } catch (e) {
      return null;
    }
  }
  
  /// 更新作用域数据
  void updateScope(Map<String, dynamic> newData) {
    _scope.addAll(newData);
  }
  
  /// 设置全局作用域
  void setGlobalScope(Map<String, dynamic> globalScope) {
    _globalScope.addAll(globalScope);
  }
  
  /// 获取作用域值
  dynamic getValue(String path) {
    final parts = path.split('.');
    dynamic current = _scope;
    
    for (final part in parts) {
      if (current == null) return null;
      if (current is Map) {
        current = current[part];
      } else if (current is List) {
        final index = int.tryParse(part);
        if (index != null && index < current.length) {
          current = current[index];
        } else {
          return null;
        }
      } else {
        return null;
      }
    }
    
    return current;
  }
  
  /// 设置作用域值
  void setValue(String path, dynamic value) {
    final parts = path.split('.');
    if (parts.length == 1) {
      _scope[path] = value;
      return;
    }
    
    dynamic current = _scope;
    for (var i = 0; i < parts.length - 1; i++) {
      final part = parts[i];
      if (current is Map && current.containsKey(part)) {
        current = current[part];
      } else {
        return;
      }
    }
    
    if (current is Map) {
      current[parts.last] = value;
    }
  }
  
  static const _keywords = {
    'true', 'false', 'null', 'undefined', 'this', 'new', 'var', 'let', 'const',
    'if', 'else', 'for', 'while', 'do', 'switch', 'case', 'break', 'continue',
    'return', 'function', 'try', 'catch', 'finally', 'throw', 'typeof', 'instanceof',
  };
  
  static const _builtInFunctions = {
    'Math', 'Array', 'Object', 'String', 'Number', 'Boolean', 'Date', 'JSON',
    'parseInt', 'parseFloat', 'isNaN', 'isFinite', 'encodeURI', 'decodeURI',
    'console', 'setTimeout', 'setInterval', 'clearTimeout', 'clearInterval',
  };
}

/// 表达式编译器
class ExpressionCompiler {
  /// 支持的表达式：
  /// - 简单绑定: {{name}}
  /// - 算术运算: {{a + b}}, {{a - b}}, {{a * b}}, {{a / b}}
  /// - 比较运算: {{a > b}}, {{a < b}}, {{a >= b}}, {{a <= b}}
  /// - 逻辑运算: {{!a}}, {{a && b}}, {{a || b}}
  /// - 三元运算: {{a ? b : c}}
  /// - 访问器: {{obj.prop}}, {{arr[0]}}
  
  /// 编译表达式为可执行函数
  String compile(String expression) {
    return _compileExpression(expression.trim());
  }
  
  String _compileExpression(String expr) {
    // 处理三元运算符
    if (expr.contains('?')) {
      return _compileTernary(expr);
    }
    
    // 处理逻辑运算符
    if (expr.contains('&&')) {
      return _compileBinaryOp(expr, '&&', '&&');
    }
    if (expr.contains('||')) {
      return _compileBinaryOp(expr, '||', '||');
    }
    
    // 处理比较运算符
    for (final op in ['>=', '<=', '==', '!=', '>', '<']) {
      if (expr.contains(op)) {
        return _compileBinaryOp(expr, op, op);
      }
    }
    
    // 处理算术运算符
    for (final op in ['+', '-', '*', '/', '%']) {
      if (expr.contains(op)) {
        // 排除字符串拼接
        final parts = expr.split(op);
        if (parts.length == 2) {
          return _compileBinaryOp(expr, op, op);
        }
      }
    }
    
    // 处理一元运算符
    if (expr.startsWith('!')) {
      final operand = _compileExpression(expr.substring(1));
      return '(scope) => !$operand';
    }
    if (expr.startsWith('-')) {
      final operand = _compileExpression(expr.substring(1));
      return '(scope) => -$operand';
    }
    
    // 处理属性访问
    if (expr.contains('.')) {
      return _compilePropertyAccess(expr);
    }
    
    // 处理数组访问
    if (expr.contains('[') && expr.endsWith(']')) {
      return _compileArrayAccess(expr);
    }
    
    // 直接返回变量值
    return _compileVariable(expr);
  }
  
  String _compileTernary(String expr) {
    final questionIndex = expr.indexOf('?');
    final colonIndex = expr.indexOf(':');
    
    if (questionIndex == -1 || colonIndex == -1) {
      return _compileExpression(expr);
    }
    
    final condition = expr.substring(0, questionIndex).trim();
    final trueExpr = expr.substring(questionIndex + 1, colonIndex).trim();
    final falseExpr = expr.substring(colonIndex + 1).trim();
    
    final compiledCond = _compileExpression(condition);
    final compiledTrue = _compileExpression(trueExpr);
    final compiledFalse = _compileExpression(falseExpr);
    
    return '(scope) => ($compiledCond(scope) ? $compiledTrue : $compiledFalse)';
  }
  
  String _compileBinaryOp(String expr, String rawOp, String compiledOp) {
    // 分割表达式，注意处理多个操作符
    final opIndex = expr.indexOf(rawOp);
    if (opIndex == -1) {
      return _compileExpression(expr);
    }
    
    final left = expr.substring(0, opIndex).trim();
    final right = expr.substring(opIndex + rawOp.length).trim();
    
    // 递归编译左右操作数
    String compiledLeft, compiledRight;
    
    // 检查左操作数是否需要继续解析
    if (_isComplexExpression(left)) {
      compiledLeft = _compileExpression(left);
    } else {
      compiledLeft = _getValue(left);
    }
    
    if (_isComplexExpression(right)) {
      compiledRight = _compileExpression(right);
    } else {
      compiledRight = _getValue(right);
    }
    
    return '(scope) => ($compiledLeft $compiledOp $compiledRight)';
  }
  
  bool _isComplexExpression(String expr) {
    // 检查是否包含需要编译的操作符
    return expr.contains('?') ||
           expr.contains('&&') ||
           expr.contains('||') ||
           expr.contains('==') ||
           expr.contains('!=') ||
           expr.contains('>=') ||
           expr.contains('<=') ||
           expr.contains('>') ||
           expr.contains('<') ||
           (expr.contains(RegExp(r'[+\-*/%]')) && expr.contains(RegExp(r'[+\-*/%]'.split('').map((c) => '\\$c').join('|'))));
  }
  
  String _compilePropertyAccess(String expr) {
    final parts = expr.split('.');
    if (parts.isEmpty) return _compileVariable(expr);
    
    final first = parts.first;
    final rest = parts.sublist(1);
    
    if (rest.isEmpty) {
      return _compileVariable(expr);
    }
    
    final firstValue = _getValue(first);
    
    var result = firstValue;
    for (final prop in rest) {
      result = '$result[$prop]';
    }
    
    return '(scope) => $result';
  }
  
  String _compileArrayAccess(String expr) {
    final match = RegExp(r'(\w+)\[([^\]]+)\]').firstMatch(expr);
    if (match == null) return _compileVariable(expr);
    
    final array = _getValue(match.group(1)!);
    final indexExpr = match.group(2)!;
    
    // 如果索引是数字，直接使用
    final index = int.tryParse(indexExpr.trim());
    if (index != null) {
      return '(scope) => $array[$index]';
    }
    
    // 否则需要动态计算索引
    final indexValue = _getValue(indexExpr.trim());
    return '(scope) => $array[$indexValue]';
  }
  
  String _compileVariable(String expr) {
    return _getValue(expr);
  }
  
  String _getValue(String expr) {
    expr = expr.trim();
    
    // 空字符串
    if (expr.isEmpty) return '""';
    
    // 字符串字面量
    if ((expr.startsWith('"') && expr.endsWith('"')) ||
        (expr.startsWith("'") && expr.endsWith("'"))) {
      return expr;
    }
    
    // 数字字面量
    final number = num.tryParse(expr);
    if (number != null) return number.toString();
    
    // 布尔字面量
    if (expr == 'true') return 'true';
    if (expr == 'false') return 'false';
    
    // null/undefined
    if (expr == 'null' || expr == 'undefined') return 'null';
    
    // 对象字面量 (简单处理)
    if (expr.startsWith('{') && expr.endsWith('}')) {
      return _compileObjectLiteral(expr);
    }
    
    // 数组字面量 (简单处理)
    if (expr.startsWith('[') && expr.endsWith(']')) {
      return _compileArrayLiteral(expr);
    }
    
    // Math 常量
    if (expr.startsWith('Math.')) {
      return '(scope) => $expr';
    }
    
    // 普通变量
    return '(scope) => (scope["$expr"] ?? scope.$expr)';
  }
  
  String _compileObjectLiteral(String expr) {
    // 简单处理：返回空对象
    return '{}';
  }
  
  String _compileArrayLiteral(String expr) {
    // 简单处理：解析数组元素
    final content = expr.substring(1, expr.length - 1);
    if (content.trim().isEmpty) return '[]';
    
    final elements = content.split(',');
    final compiledElements = elements.map((e) => _getValue(e.trim())).toList();
    
    return '[${compiledElements.join(', ')}]';
  }
  
  /// 动态执行表达式
  dynamic execute(String expression, Map<String, dynamic> scope) {
    final code = compile(expression);
    try {
      // 注意：这里需要一个安全的评估方式
      // 实际实现应该使用更安全的方法
      return _safeEval(code, scope);
    } catch (e) {
      return null;
    }
  }
  
  dynamic _safeEval(String code, Map<String, dynamic> scope) {
    // 简化的评估实现
    // 实际应该使用更安全的方法，如使用 Dart 的镜像或预编译
    try {
      // 创建闭包函数
      final fn = _createFunction(code);
      return fn(scope);
    } catch (e) {
      return null;
    }
  }
  
  Function(Map<String, dynamic>) _createFunction(String code) {
    // 这里应该解析代码并创建函数
    // 简化实现
    return (scope) {
      // 模拟函数执行
      return scope;
    };
  }
}

/// 双向绑定处理
class TwoWayBinding {
  /// 解析绑定表达式
  /// 例如: value="{{name}}" -> name
  String? parseBindingExpression(String attrValue) {
    if (attrValue.isEmpty) return null;
    
    final match = RegExp(r'^\{\{([^}]+)\}\}$').firstMatch(attrValue);
    if (match != null) {
      return match.group(1)!.trim();
    }
    
    return null;
  }
  
  /// 提取数据路径
  /// 例如: "user.profile.name" -> ["user", "profile", "name"]
  List<String> extractDataPath(String expression) {
    return expression.split('.');
  }
  
  /// 创建更新回调
  Function(dynamic value) createUpdateCallback(
    String path,
    Function(String path, dynamic value) setter,
  ) {
    return (dynamic value) {
      setter(path, value);
    };
  }
  
  /// 解析双向绑定属性
  /// 返回属性名和绑定路径
  Map<String, String>? parseTwoWayBinding(String attrName, String attrValue) {
    // 支持的格式:
    // value="{{name}}" -> {property: 'value', path: 'name'}
    // checked="{{isChecked}}" -> {property: 'checked', path: 'isChecked'}
    
    final bindingPath = parseBindingExpression(attrValue);
    if (bindingPath != null) {
      return {
        'property': attrName,
        'path': bindingPath,
      };
    }
    
    return null;
  }
  
  /// 检查属性是否为绑定属性
  bool isBindingProperty(String attrValue) {
    return attrValue.contains('{{') && attrValue.contains('}}');
  }
  
  /// 提取属性中的绑定表达式
  List<String> extractBindingExpressions(String attrValue) {
    final matches = RegExp(r'\{\{([^}]+)\}\}').allMatches(attrValue);
    return matches.map((m) => m.group(1)!.trim()).toList();
  }
  
  /// 检查是否为简单绑定（无复杂表达式）
  bool isSimpleBinding(String expression) {
    // 简单绑定：只包含变量名，不包含操作符
    final cleanExpr = expression.trim();
    return !cleanExpr.contains('+') &&
           !cleanExpr.contains('-') &&
           !cleanExpr.contains('*') &&
           !cleanExpr.contains('/') &&
           !cleanExpr.contains('%') &&
           !cleanExpr.contains('?') &&
           !cleanExpr.contains(':') &&
           !cleanExpr.contains('&&') &&
           !cleanExpr.contains('||') &&
           !cleanExpr.contains('>') &&
           !cleanExpr.contains('<') &&
           !cleanExpr.contains('==') &&
           !cleanExpr.contains('!=');
  }
}

/// 格式化工具
class FormatUtils {
  /// 格式化数字
  static String formatNumber(num value, {int? precision}) {
    if (precision != null) {
      return value.toStringAsFixed(precision);
    }
    return value.toString();
  }
  
  /// 格式化货币
  static String formatCurrency(num value, {String symbol = '¥', int precision = 2}) {
    final formatted = value.toStringAsFixed(precision);
    return '$symbol$formatted';
  }
  
  /// 格式化日期
  static String formatDate(DateTime date, {String pattern = 'yyyy-MM-dd'}) {
    return pattern
        .replaceAll('yyyy', date.year.toString())
        .replaceAll('MM', date.month.toString().padLeft(2, '0'))
        .replaceAll('dd', date.day.toString().padLeft(2, '0'))
        .replaceAll('HH', date.hour.toString().padLeft(2, '0'))
        .replaceAll('mm', date.minute.toString().padLeft(2, '0'))
        .replaceAll('ss', date.second.toString().padLeft(2, '0'));
  }
  
  /// 格式化相对时间
  static String formatRelativeTime(DateTime date) {
    final now = DateTime.now();
    final diff = now.difference(date);
    
    if (diff.inDays > 365) {
      return '${(diff.inDays / 365).floor()}年前';
    }
    if (diff.inDays > 30) {
      return '${(diff.inDays / 30).floor()}个月前';
    }
    if (diff.inDays > 0) {
      return '${diff.inDays}天前';
    }
    if (diff.inHours > 0) {
      return '${diff.inHours}小时前';
    }
    if (diff.inMinutes > 0) {
      return '${diff.inMinutes}分钟前';
    }
    return '刚刚';
  }
  
  /// 截断字符串
  static String truncate(String text, int maxLength, {String suffix = '...'}) {
    if (text.length <= maxLength) {
      return text;
    }
    return '${text.substring(0, maxLength - suffix.length)}$suffix';
  }
  
  /// 手机号脱敏
  static String maskPhone(String phone) {
    if (phone.length != 11) return phone;
    return '${phone.substring(0, 3)}****${phone.substring(7)}';
  }
  
  /// 身份证号脱敏
  static String maskIdCard(String idCard) {
    if (idCard.length < 8) return idCard;
    return '${idCard.substring(0, 4)}****${idCard.substring(idCard.length - 4)}';
  }
}

/// WXML 过滤器
class WxmlFilters {
  /// 首字母大写
  static String capitalize(String value) {
    if (value.isEmpty) return value;
    return value[0].toUpperCase() + value.substring(1);
  }
  
  /// 小写
  static String lowercase(String value) {
    return value.toLowerCase();
  }
  
  /// 大写
  static String uppercase(String value) {
    return value.toUpperCase();
  }
  
  /// 字符串长度
  static int length(dynamic value) {
    if (value is String) return value.length;
    if (value is List) return value.length;
    if (value is Map) return value.length;
    return 0;
  }
  
  /// 是否为空
  static bool isEmpty(dynamic value) {
    if (value == null) return true;
    if (value is String) return value.isEmpty;
    if (value is List) return value.isEmpty;
    if (value is Map) return value.isEmpty;
    return false;
  }
  
  /// JSON 序列化
  static String json(dynamic value) {
    return value.toString();
  }
  
  /// 取整
  static int floor(double value) {
    return value.floor();
  }
  
  /// 四舍五入
  static int round(double value) {
    return value.round();
  }
  
  /// 取小数位数
  static String toFixed(double value, int precision) {
    return value.toStringAsFixed(precision);
  }
}
