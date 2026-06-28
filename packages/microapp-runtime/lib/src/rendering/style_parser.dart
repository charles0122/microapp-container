import 'package:flutter/material.dart';

/// WXSS 样式解析器
class StyleParser {
  /// 解析 WXSS 样式字符串
  /// 返回选择器到样式规则的映射
  Map<String, Map<String, dynamic>> parse(String wxss) {
    if (wxss.trim().isEmpty) {
      return {};
    }

    final styles = <String, Map<String, dynamic>>{};
    
    // 分割样式规则
    final rules = _splitRules(wxss);
    
    for (final rule in rules) {
      if (rule.trim().isEmpty) continue;
      
      final parsed = _parseRule(rule);
      if (parsed != null) {
        styles[parsed['selector'] as String] = parsed['styles'] as Map<String, dynamic>;
      }
    }
    
    return styles;
  }
  
  /// 解析单个样式规则
  Map<String, dynamic>? parseRule(String selector, String styles) {
    final styleMap = _parseStyleContent(styles);
    return {
      'selector': selector,
      'styles': styleMap,
    };
  }
  
  List<String> _splitRules(String wxss) {
    final rules = <String>[];
    var current = StringBuffer();
    var braceCount = 0;
    var inComment = false;
    
    for (var i = 0; i < wxss.length; i++) {
      final char = wxss[i];
      
      // 处理注释
      if (char == '/' && i + 1 < wxss.length && wxss[i + 1] == '*') {
        inComment = true;
        i++;
        continue;
      }
      if (char == '*' && i + 1 < wxss.length && wxss[i + 1] == '/') {
        inComment = false;
        i++;
        continue;
      }
      
      if (inComment) continue;
      
      if (char == '{') {
        braceCount++;
        current.write(char);
      } else if (char == '}') {
        braceCount--;
        current.write(char);
        if (braceCount == 0) {
          rules.add(current.toString());
          current = StringBuffer();
        }
      } else {
        current.write(char);
      }
    }
    
    if (current.isNotEmpty && braceCount == 0) {
      rules.add(current.toString());
    }
    
    return rules;
  }
  
  Map<String, dynamic>? _parseRule(String rule) {
    final braceIndex = rule.indexOf('{');
    if (braceIndex == -1) return null;
    
    final selector = rule.substring(0, braceIndex).trim();
    if (selector.isEmpty) return null;
    
    var stylesContent = rule.substring(braceIndex + 1);
    if (stylesContent.endsWith('}')) {
      stylesContent = stylesContent.substring(0, stylesContent.length - 1);
    }
    
    final styles = _parseStyleContent(stylesContent);
    
    return {
      'selector': selector,
      'styles': styles,
    };
  }
  
  Map<String, dynamic> _parseStyleContent(String content) {
    final styles = <String, dynamic>{};
    
    // 处理多行样式
    content = content.replaceAll(RegExp(r'\s+'), ' ');
    
    final declarations = content.split(';');
    for (var declaration in declarations) {
      declaration = declaration.trim();
      if (declaration.isEmpty) continue;
      
      final colonIndex = declaration.indexOf(':');
      if (colonIndex == -1) continue;
      
      final property = declaration.substring(0, colonIndex).trim();
      var value = declaration.substring(colonIndex + 1).trim();
      
      // 移除多余的分号和空格
      value = value.replaceAll(RegExp(r'[;\s]+$'), '');
      
      if (property.isNotEmpty) {
        styles[property] = value;
      }
    }
    
    return styles;
  }
}

/// 样式计算器
class StyleCalculator {
  final Map<String, Map<String, dynamic>> _globalStyles;
  final double screenWidth;
  final double _fontScale;
  
  StyleCalculator({
    Map<String, Map<String, dynamic>>? globalStyles,
    this.screenWidth = 375.0,
    double fontScale = 1.0,
  }) : _globalStyles = globalStyles ?? {},
       _fontScale = fontScale;
  
  /// 计算元素的最终样式
  Map<String, dynamic> computeStyle({
    List<String>? classes,
    String? inlineStyle,
    Map<String, dynamic>? elementAttrs,
  }) {
    final result = <String, dynamic>{};
    
    // 1. 处理全局样式
    if (classes != null) {
      for (final className in classes) {
        if (className.isEmpty) continue;
        
        // 精确类名匹配
        final exactStyle = _globalStyles['.$className'];
        if (exactStyle != null) {
          _mergeStyles(result, exactStyle);
        }
        
        // 标签名匹配 (例如 view.button)
        for (final entry in _globalStyles.entries) {
          final selector = entry.key;
          if (selector.startsWith('.') && selector.endsWith('.$className')) {
            _mergeStyles(result, entry.value);
          }
        }
      }
    }
    
    // 2. 处理内联样式
    if (inlineStyle != null && inlineStyle.isNotEmpty) {
      final inlineParsed = _parseInlineStyle(inlineStyle);
      _mergeStyles(result, inlineParsed);
    }
    
    // 3. 处理元素属性
    if (elementAttrs != null) {
      // id 样式
      final id = elementAttrs['id'] as String?;
      if (id != null) {
        final idStyle = _globalStyles['#$id'];
        if (idStyle != null) {
          _mergeStyles(result, idStyle);
        }
      }
      
      // style 属性
      final styleAttr = elementAttrs['style'] as String?;
      if (styleAttr != null && styleAttr.isNotEmpty) {
        final styleParsed = _parseInlineStyle(styleAttr);
        _mergeStyles(result, styleParsed);
      }
    }
    
    return result;
  }
  
  void _mergeStyles(Map<String, dynamic> target, Map<String, dynamic> source) {
    for (final entry in source.entries) {
      target[entry.key] = entry.value;
    }
  }
  
  Map<String, dynamic> _parseInlineStyle(String style) {
    final styles = <String, dynamic>{};
    final declarations = style.split(';');
    
    for (var declaration in declarations) {
      declaration = declaration.trim();
      if (declaration.isEmpty) continue;
      
      final colonIndex = declaration.indexOf(':');
      if (colonIndex == -1) continue;
      
      final property = declaration.substring(0, colonIndex).trim();
      var value = declaration.substring(colonIndex + 1).trim();
      value = value.replaceAll(RegExp(r'[;\s]+$'), '');
      
      if (property.isNotEmpty) {
        styles[property] = _convertValue(property, value);
      }
    }
    
    return styles;
  }
  
  dynamic _convertValue(String property, String value) {
    // 数值转换
    if (_numericProperties.contains(property)) {
      return _convertUnit(value, property);
    }
    
    // 布尔属性
    if (_booleanProperties.contains(property)) {
      return value == 'true' || value == '1';
    }
    
    return value;
  }
  
  static const _numericProperties = {
    'width',
    'height',
    'min-width',
    'max-width',
    'min-height',
    'max-height',
    'font-size',
    'line-height',
    'border-width',
    'border-radius',
    'padding',
    'padding-top',
    'padding-right',
    'padding-bottom',
    'padding-left',
    'margin',
    'margin-top',
    'margin-right',
    'margin-bottom',
    'margin-left',
    'top',
    'left',
    'right',
    'bottom',
    'opacity',
    'z-index',
  };
  
  static const _booleanProperties = {
    'disabled',
    'checked',
    'readonly',
    'multiple',
    'autofocus',
  };
  
  /// 转换 WXSS 单位到 Flutter 单位
  double convertUnit(String value, String property) {
    if (value.isEmpty) return 0;
    
    // 处理 calc() 表达式
    if (value.contains('calc(')) {
      return _evaluateCalc(value);
    }
    
    // 处理纯数字
    final numericValue = double.tryParse(value);
    if (numericValue != null) {
      return numericValue * _getUnitScale(value, property);
    }
    
    // 解析带单位的值
    final match = RegExp(r'^(-?\d+(?:\.\d+)?)(rpx|px|vw|vh|%|em|rem)?$').firstMatch(value);
    if (match == null) return 0;
    
    final number = double.parse(match.group(1)!);
    final unit = match.group(2) ?? 'px';
    
    return number * _getUnitMultiplier(unit);
  }
  
  double _getUnitScale(String value, String property) {
    // rpx (Responsive Pixel) - 基于屏幕宽度
    if (value.endsWith('rpx')) {
      return _fontScale;
    }
    return 1.0;
  }
  
  double _getUnitMultiplier(String unit) {
    switch (unit) {
      case 'rpx':
        return screenWidth / 750.0 * _fontScale;
      case 'px':
        return 1.0;
      case 'vw':
        return screenWidth / 100.0;
      case 'vh':
        return 750.0 / 100.0; // 假设视口高度为 750
      case '%':
        return 0.01; // 需要上下文
      case 'em':
        return 14.0 * _fontScale; // 基于字体大小
      case 'rem':
        return 14.0 * _fontScale;
      default:
        return 1.0;
    }
  }
  
  double _evaluateCalc(String expr) {
    // 简单的 calc() 表达式求值
    // 例如: calc(100% - 20px)
    expr = expr.replaceAll('calc(', '').replaceAll(')', '');
    expr = expr.replaceAll(' ', '');
    
    // 处理加减法
    if (expr.contains('+')) {
      final parts = expr.split('+');
      var result = 0.0;
      for (final part in parts) {
        result += convertUnit(part.trim(), 'width');
      }
      return result;
    }
    
    if (expr.contains('-')) {
      final parts = expr.split('-');
      var result = convertUnit(parts[0].trim(), 'width');
      for (var i = 1; i < parts.length; i++) {
        result -= convertUnit(parts[i].trim(), 'width');
      }
      return result;
    }
    
    return convertUnit(expr, 'width');
  }
}

/// 样式转换映射
class StyleMapper {
  /// CSS 属性到 Flutter 属性的映射
  static const Map<String, String> cssToFlutter = {
    'color': 'color',
    'font-size': 'fontSize',
    'font-weight': 'fontWeight',
    'text-align': 'textAlign',
    'background-color': 'backgroundColor',
    'border': 'border',
    'border-width': 'borderWidth',
    'border-color': 'borderColor',
    'border-radius': 'borderRadius',
    'padding': 'padding',
    'padding-top': 'paddingTop',
    'padding-right': 'paddingRight',
    'padding-bottom': 'paddingBottom',
    'padding-left': 'paddingLeft',
    'margin': 'margin',
    'margin-top': 'marginTop',
    'margin-right': 'marginRight',
    'margin-bottom': 'marginBottom',
    'margin-left': 'marginLeft',
    'width': 'width',
    'height': 'height',
    'min-width': 'minWidth',
    'max-width': 'maxWidth',
    'min-height': 'minHeight',
    'max-height': 'maxHeight',
    'display': 'display',
    'flex-direction': 'flexDirection',
    'justify-content': 'mainAxisAlignment',
    'align-items': 'crossAxisAlignment',
    'align-self': 'alignSelf',
    'flex': 'flex',
    'flex-grow': 'flexGrow',
    'flex-shrink': 'flexShrink',
    'flex-wrap': 'flexWrap',
    'position': 'position',
    'left': 'left',
    'top': 'top',
    'right': 'right',
    'bottom': 'bottom',
    'opacity': 'opacity',
    'overflow': 'overflow',
    'visibility': 'visibility',
    'z-index': 'zIndex',
    'line-height': 'lineHeight',
    'letter-spacing': 'letterSpacing',
    'text-decoration': 'textDecoration',
    'text-overflow': 'textOverflow',
    'white-space': 'whiteSpace',
    'object-fit': 'objectFit',
  };
  
  /// CSS display 值转换
  static MainAxisAlignment parseJustifyContent(String? value) {
    switch (value) {
      case 'flex-start':
        return MainAxisAlignment.start;
      case 'center':
        return MainAxisAlignment.center;
      case 'flex-end':
        return MainAxisAlignment.end;
      case 'space-between':
        return MainAxisAlignment.spaceBetween;
      case 'space-around':
        return MainAxisAlignment.spaceAround;
      case 'space-evenly':
        return MainAxisAlignment.spaceEvenly;
      default:
        return MainAxisAlignment.start;
    }
  }
  
  /// CSS align-items 值转换
  static CrossAxisAlignment parseAlignItems(String? value) {
    switch (value) {
      case 'stretch':
        return CrossAxisAlignment.stretch;
      case 'flex-start':
        return CrossAxisAlignment.start;
      case 'flex-end':
        return CrossAxisAlignment.end;
      case 'center':
        return CrossAxisAlignment.center;
      case 'baseline':
        return CrossAxisAlignment.baseline;
      default:
        return CrossAxisAlignment.start;
    }
  }
  
  /// CSS flex-direction 值转换
  static Axis parseFlexDirection(String? value) {
    switch (value) {
      case 'row':
        return Axis.horizontal;
      case 'row-reverse':
        return Axis.horizontal;
      case 'column':
        return Axis.vertical;
      case 'column-reverse':
        return Axis.vertical;
      default:
        return Axis.vertical;
    }
  }
  
  /// CSS flex-wrap 值转换
  static WrapAlignment parseFlexWrap(String? value) {
    switch (value) {
      case 'nowrap':
        return WrapAlignment.start;
      case 'wrap':
        return WrapAlignment.start;
      case 'wrap-reverse':
        return WrapAlignment.end;
      default:
        return WrapAlignment.start;
    }
  }
  
  /// CSS position 值转换
  static BoxFit parseObjectFit(String? value) {
    switch (value) {
      case 'fill':
        return BoxFit.fill;
      case 'contain':
        return BoxFit.contain;
      case 'cover':
        return BoxFit.cover;
      case 'scale-down':
        return BoxFit.scaleDown;
      case 'none':
        return BoxFit.none;
      default:
        return BoxFit.contain;
    }
  }
  
  /// CSS overflow 值转换
  static clips parseOverflow(String? value) {
    switch (value) {
      case 'hidden':
        return clips.hardEdge;
      case 'scroll':
        return clips.antiAlias;
      case 'visible':
        return clips.none;
      default:
        return clips.none;
    }
  }
  
  /// 解析颜色
  static Color parseColor(String? colorStr) {
    if (colorStr == null || colorStr.isEmpty) {
      return Colors.transparent;
    }
    
    // 预定义颜色名称
    if (_namedColors.containsKey(colorStr.toLowerCase())) {
      return _namedColors[colorStr.toLowerCase()]!;
    }
    
    // 十六进制颜色
    if (colorStr.startsWith('#')) {
      return _parseHexColor(colorStr);
    }
    
    // rgb/rgba
    if (colorStr.startsWith('rgb')) {
      return _parseRgbColor(colorStr);
    }
    
    return Colors.transparent;
  }
  
  static Color _parseHexColor(String hex) {
    hex = hex.substring(1);
    
    if (hex.length == 3) {
      hex = hex.split('').map((c) => '$c$c').join();
    }
    
    if (hex.length == 6) {
      hex = 'FF$hex';
    }
    
    final value = int.tryParse(hex, radix: 16);
    if (value != null) {
      return Color(value);
    }
    
    return Colors.transparent;
  }
  
  static Color _parseRgbColor(String rgb) {
    final match = RegExp(r'rgba?\s*\(\s*(\d+)\s*,\s*(\d+)\s*,\s*(\d+)\s*(?:,\s*([\d.]+))?\s*\)').firstMatch(rgb);
    if (match != null) {
      final r = int.parse(match.group(1)!);
      final g = int.parse(match.group(2)!);
      final b = int.parse(match.group(3)!);
      final a = match.group(4) != null ? double.parse(match.group(4)!) : 1.0;
      return Color.fromRGBO(r, g, b, a);
    }
    return Colors.transparent;
  }
  
  static const Map<String, Color> _namedColors = {
    'black': Colors.black,
    'white': Colors.white,
    'red': Colors.red,
    'green': Colors.green,
    'blue': Colors.blue,
    'yellow': Colors.yellow,
    'orange': Colors.orange,
    'purple': Colors.purple,
    'pink': Colors.pink,
    'grey': Colors.grey,
    'gray': Colors.grey,
    'cyan': Colors.cyan,
    'teal': Colors.teal,
    'amber': Colors.amber,
    'brown': Colors.brown,
    'indigo': Colors.indigo,
    'lime': Colors.lime,
    'transparent': Colors.transparent,
  };
  
  /// 解析字体粗细
  static FontWeight parseFontWeight(String? value) {
    switch (value) {
      case '100':
      case 'thin':
        return FontWeight.w100;
      case '200':
      case 'extra-light':
        return FontWeight.w200;
      case '300':
      case 'light':
        return FontWeight.w300;
      case '400':
      case 'normal':
        return FontWeight.w400;
      case '500':
      case 'medium':
        return FontWeight.w500;
      case '600':
      case 'semi-bold':
        return FontWeight.w600;
      case '700':
      case 'bold':
        return FontWeight.w700;
      case '800':
      case 'extra-bold':
        return FontWeight.w800;
      case '900':
      case 'black':
        return FontWeight.w900;
      default:
        return FontWeight.normal;
    }
  }
  
  /// 解析文本装饰
  static TextDecoration parseTextDecoration(String? value) {
    if (value == null || value == 'none') {
      return TextDecoration.none;
    }
    
    final decorations = <TextDecoration>[];
    final parts = value.split(' ');
    
    for (final part in parts) {
      switch (part) {
        case 'underline':
          decorations.add(TextDecoration.underline);
          break;
        case 'overline':
          decorations.add(TextDecoration.overline);
          break;
        case 'line-through':
          decorations.add(TextDecoration.lineThrough);
          break;
      }
    }
    
    return decorations.isEmpty ? TextDecoration.none : decorations.first;
  }
  
  /// 解析文本对齐
  static TextAlign parseTextAlign(String? value) {
    switch (value) {
      case 'left':
        return TextAlign.left;
      case 'right':
        return TextAlign.right;
      case 'center':
        return TextAlign.center;
      case 'justify':
        return TextAlign.justify;
      case 'start':
        return TextAlign.start;
      case 'end':
        return TextAlign.end;
      default:
        return TextAlign.start;
    }
  }
  
  /// 解析文本溢出
  static TextOverflow parseTextOverflow(String? value) {
    switch (value) {
      case 'clip':
        return TextOverflow.clip;
      case 'ellipsis':
        return TextOverflow.ellipsis;
      case 'fade':
        return TextOverflow.fade;
      default:
        return TextOverflow.clip;
    }
  }
  
  /// 解析空白处理
  static WhiteSpace parseWhiteSpace(String? value) {
    switch (value) {
      case 'normal':
        return WhiteSpace.normal;
      case 'nowrap':
        return WhiteSpace.nowrap;
      case 'pre':
        return WhiteSpace.pre;
      case 'pre-wrap':
        return WhiteSpace.preWrap;
      case 'pre-line':
        return WhiteSpace.preLine;
      default:
        return WhiteSpace.normal;
    }
  }
}

/// 样式工具类
class StyleUtils {
  /// 将样式 Map 转换为 Flutter TextStyle
  static TextStyle? toTextStyle(Map<String, dynamic> style) {
    if (style.isEmpty) return null;
    
    final color = style['color'];
    final fontSize = style['font-size'];
    final fontWeight = style['font-weight'];
    final textDecoration = style['text-decoration'];
    final letterSpacing = style['letter-spacing'];
    final lineHeight = style['line-height'];
    
    if (color == null && fontSize == null && fontWeight == null) {
      return null;
    }
    
    return TextStyle(
      color: color is Color ? color : StyleMapper.parseColor(color as String?),
      fontSize: fontSize is num ? fontSize.toDouble() : double.tryParse(fontSize?.toString() ?? ''),
      fontWeight: fontWeight is FontWeight ? fontWeight : StyleMapper.parseFontWeight(fontWeight as String?),
      decoration: textDecoration is TextDecoration ? textDecoration : StyleMapper.parseTextDecoration(textDecoration as String?),
      letterSpacing: letterSpacing is num ? letterSpacing.toDouble() : double.tryParse(letterSpacing?.toString() ?? ''),
      height: lineHeight is num ? lineHeight.toDouble() : double.tryParse(lineHeight?.toString() ?? ''),
    );
  }
  
  /// 将样式 Map 转换为 Flutter BoxDecoration
  static BoxDecoration? toBoxDecoration(Map<String, dynamic> style) {
    final decorations = <BoxDecoration>[];
    
    // 背景色
    if (style.containsKey('background-color')) {
      decorations.add(BoxDecoration(
        color: StyleMapper.parseColor(style['background-color'] as String?),
      ));
    }
    
    // 边框
    if (style.containsKey('border')) {
      final borderWidth = style['border-width'] ?? '1px';
      final borderColor = style['border-color'] ?? '#000000';
      decorations.add(BoxDecoration(
        border: Border.all(
          color: StyleMapper.parseColor(borderColor as String?),
          width: double.tryParse(borderWidth.toString().replaceAll('px', '')) ?? 1,
        ),
      ));
    } else if (style.containsKey('border-width') || style.containsKey('border-color')) {
      decorations.add(BoxDecoration(
        border: Border.all(
          color: StyleMapper.parseColor(style['border-color'] as String?),
          width: double.tryParse(style['border-width']?.toString().replaceAll('px', '') ?? '1') ?? 1,
        ),
      ));
    }
    
    // 圆角
    if (style.containsKey('border-radius')) {
      final radius = style['border-radius'];
      final radiusValue = radius is num 
          ? radius.toDouble() 
          : double.tryParse(radius?.toString().replaceAll('px', '') ?? '') ?? 0;
      decorations.add(BoxDecoration(
        borderRadius: BorderRadius.circular(radiusValue),
      ));
    }
    
    if (decorations.isEmpty) return null;
    return decorations.last;
  }
  
  /// 将样式 Map 转换为 EdgeInsets
  static EdgeInsets? toPadding(Map<String, dynamic> style) {
    if (style.containsKey('padding')) {
      final padding = style['padding'];
      if (padding is num) {
        return EdgeInsets.all(padding.toDouble());
      }
      if (padding is String) {
        return _parsePaddingString(padding);
      }
    }
    
    double? top, right, bottom, left;
    if (style.containsKey('padding-top')) {
      top = _parseNumericValue(style['padding-top']);
    }
    if (style.containsKey('padding-right')) {
      right = _parseNumericValue(style['padding-right']);
    }
    if (style.containsKey('padding-bottom')) {
      bottom = _parseNumericValue(style['padding-bottom']);
    }
    if (style.containsKey('padding-left')) {
      left = _parseNumericValue(style['padding-left']);
    }
    
    if (top != null || right != null || bottom != null || left != null) {
      return EdgeInsets.only(
        top: top ?? 0,
        right: right ?? 0,
        bottom: bottom ?? 0,
        left: left ?? 0,
      );
    }
    
    return null;
  }
  
  static EdgeInsets? _parsePaddingString(String padding) {
    final parts = padding.split(RegExp(r'[,\s]+'));
    if (parts.length == 1) {
      final value = _parseNumericValue(parts[0]);
      if (value != null) return EdgeInsets.all(value);
    } else if (parts.length == 2) {
      final vertical = _parseNumericValue(parts[0]);
      final horizontal = _parseNumericValue(parts[1]);
      if (vertical != null && horizontal != null) {
        return EdgeInsets.symmetric(vertical: vertical, horizontal: horizontal);
      }
    } else if (parts.length == 4) {
      final top = _parseNumericValue(parts[0]);
      final right = _parseNumericValue(parts[1]);
      final bottom = _parseNumericValue(parts[2]);
      final left = _parseNumericValue(parts[3]);
      if (top != null && right != null && bottom != null && left != null) {
        return EdgeInsets.only(top: top, right: right, bottom: bottom, left: left);
      }
    }
    return null;
  }
  
  static double? _parseNumericValue(dynamic value) {
    if (value is num) return value.toDouble();
    if (value is String) {
      return double.tryParse(value.replaceAll('px', ''));
    }
    return null;
  }
}
