import 'package:flutter/material.dart';
import 'package:xml/xml.dart';

/// WXML 节点类型
enum WxmlNodeType {
  element,
  text,
  interpolation,
  template,
}

/// WXML 解析器
/// 负责将 WXML 字符串解析为 AST
class WxmlParser {
  /// 解析 WXML 字符串为 AST
  WxmlNode parse(String wxml) {
    if (wxml.trim().isEmpty) {
      return WxmlElement(
        type: 'view',
        attributes: {},
        children: [],
      );
    }

    try {
      final document = XmlDocument.parse(wxml);
      return _parseNode(document.rootElement);
    } catch (e) {
      // 如果 XML 解析失败，尝试处理不完整的 WXML
      return _parseFragment(wxml);
    }
  }

  /// 解析模板
  Map<String, WxmlNode> parseTemplates(String wxml) {
    final templates = <String, WxmlNode>{};
    
    try {
      final document = XmlDocument.parse(wxml);
      for (final node in document.rootElement.children) {
        if (node is XmlElement && node.name.local == 'template') {
          final name = node.getAttribute('name') ?? '';
          if (name.isNotEmpty) {
            templates[name] = _parseNode(node);
          }
        }
      }
    } catch (e) {
      // 忽略解析错误
    }
    
    return templates;
  }

  /// 解析单个节点
  WxmlNode _parseNode(XmlElement element) {
    final tagName = element.name.local;
    final attributes = <String, String>{};
    
    for (final attr in element.attributes) {
      attributes[attr.name.local] = attr.value;
    }

    final children = <WxmlNode>[];

    for (final child in element.children) {
      if (child is XmlText) {
        final text = child.value;
        if (text.trim().isNotEmpty) {
          // 检查是否包含插值表达式
          final interpolations = _extractInterpolations(text);
          if (interpolations.isNotEmpty) {
            // 混合文本和插值
            final parts = _splitByInterpolation(text);
            for (final part in parts) {
              if (part.isEmpty) continue;
              if (_isInterpolation(part)) {
                children.add(WxmlInterpolation(
                  expression: _extractInterpolationExpression(part),
                ));
              } else {
                children.add(WxmlText(textContent: part));
              }
            }
          } else {
            children.add(WxmlText(textContent: text));
          }
        }
      } else if (child is XmlElement) {
        children.add(_parseNode(child));
      }
    }

    return WxmlElement(
      type: tagName,
      attributes: attributes,
      children: children,
    );
  }

  /// 解析片段（用于处理不完整的 XML）
  WxmlNode _parseFragment(String wxml) {
    // 移除注释
    final cleanedWxml = wxml.replaceAll(RegExp(r'<!--[\s\S]*?-->'), '');
    
    // 简单的标签解析
    final rootChildren = <WxmlNode>[];
    final tagPattern = RegExp(r'<(\w+)([^>]*)>([\s\S]*?)</\1>');
    
    var currentIndex = 0;
    final matches = tagPattern.allMatches(cleanedWxml);
    
    for (final match in matches) {
      // 处理标签前的文本
      if (match.start > currentIndex) {
        final textBefore = cleanedWxml.substring(currentIndex, match.start).trim();
        if (textBefore.isNotEmpty) {
          rootChildren.add(WxmlText(textContent: textBefore));
        }
      }
      
      final tagName = match.group(1)!;
      final attrsStr = match.group(2) ?? '';
      final content = match.group(3) ?? '';
      
      final attributes = _parseAttributes(attrsStr);
      
      // 递归解析子内容
      final children = <WxmlNode>[];
      if (content.trim().isNotEmpty) {
        final childResult = _parseFragment(content);
        if (childResult is WxmlElement && childResult.children.isNotEmpty) {
          children.addAll(childResult.children);
        } else if (childResult is WxmlText) {
          children.add(childResult);
        } else if (childResult is WxmlInterpolation) {
          children.add(childResult);
        }
      }
      
      rootChildren.add(WxmlElement(
        type: tagName,
        attributes: attributes,
        children: children,
      ));
      
      currentIndex = match.end;
    }
    
    // 处理剩余文本
    if (currentIndex < cleanedWxml.length) {
      final remaining = cleanedWxml.substring(currentIndex).trim();
      if (remaining.isNotEmpty) {
        rootChildren.add(WxmlText(textContent: remaining));
      }
    }
    
    if (rootChildren.isEmpty) {
      return WxmlElement(type: 'view', attributes: {}, children: []);
    }
    
    if (rootChildren.length == 1) {
      return rootChildren.first;
    }
    
    return WxmlElement(
      type: 'view',
      attributes: {'_isFragment': 'true'},
      children: rootChildren,
    );
  }

  /// 解析属性字符串
  Map<String, String> _parseAttributes(String attrsStr) {
    final attributes = <String, String>{};
    final pattern = RegExp(r'(\w+)=["\']([^"\']*)["\']');
    
    for (final match in pattern.allMatches(attrsStr)) {
      attributes[match.group(1)!] = match.group(2) ?? '';
    }
    
    return attributes;
  }

  /// 提取插值表达式
  List<String> _extractInterpolations(String text) {
    final pattern = RegExp(r'\{\{([^}]+)\}\}');
    return pattern.allMatches(text).map((m) => m.group(1)!).toList();
  }

  /// 检查字符串是否为插值表达式
  bool _isInterpolation(String text) {
    return text.trim().startsWith('{{') && text.trim().endsWith('}}');
  }

  /// 提取插值表达式内容
  String _extractInterpolationExpression(String text) {
    final trimmed = text.trim();
    if (trimmed.startsWith('{{') && trimmed.endsWith('}}')) {
      return trimmed.substring(2, trimmed.length - 2).trim();
    }
    return text;
  }

  /// 按插值分割文本
  List<String> _splitByInterpolation(String text) {
    final parts = <String>[];
    final pattern = RegExp(r'(\{\{[^}]+\}\})');
    
    var lastEnd = 0;
    for (final match in pattern.allMatches(text)) {
      if (match.start > lastEnd) {
        parts.add(text.substring(lastEnd, match.start));
      }
      parts.add(match.group(0)!);
      lastEnd = match.end;
    }
    
    if (lastEnd < text.length) {
      parts.add(text.substring(lastEnd));
    }
    
    return parts;
  }
}

/// AST 节点基类
abstract class WxmlNode {
  String get type;
  Map<String, String> get attributes;
  List<WxmlNode> get children;
  String? get textContent;
  
  const WxmlNode();
}

/// 元素节点
class WxmlElement extends WxmlNode {
  @override
  final String type;
  
  @override
  final Map<String, String> attributes;
  
  @override
  final List<WxmlNode> children;
  
  @override
  String? get textContent => null;
  
  const WxmlElement({
    required this.type,
    this.attributes = const {},
    this.children = const [],
  });
  
  /// 检查是否有子节点
  bool get hasChildren => children.isNotEmpty;
  
  /// 获取第一个子元素
  WxmlElement? get firstChild {
    for (final child in children) {
      if (child is WxmlElement) {
        return child;
      }
    }
    return null;
  }
  
  /// 查找所有子元素
  List<WxmlElement> findAll(String type) {
    final result = <WxmlElement>[];
    _findAllRecursive(this, type, result);
    return result;
  }
  
  void _findAllRecursive(WxmlElement node, String type, List<WxmlElement> result) {
    if (node.type == type) {
      result.add(node);
    }
    for (final child in node.children) {
      if (child is WxmlElement) {
        _findAllRecursive(child, type, result);
      }
    }
  }
}

/// 文本节点
class WxmlText extends WxmlNode {
  @override
  String get type => 'text';
  
  @override
  Map<String, String> get attributes => const {};
  
  @override
  List<WxmlNode> get children => const [];
  
  @override
  final String? textContent;
  
  const WxmlText({this.textContent});
  
  @override
  String toString() => 'WxmlText("$textContent")';
}

/// 插值节点
class WxmlInterpolation extends WxmlNode {
  @override
  String get type => 'interpolation';
  
  @override
  Map<String, String> get attributes => const {};
  
  @override
  List<WxmlNode> get children => const [];
  
  @override
  String? get textContent => expression;
  
  final String expression;
  
  const WxmlInterpolation({required this.expression});
  
  @override
  String toString() => 'WxmlInterpolation("$expression")';
}

/// 模板节点
class WxmlTemplate extends WxmlNode {
  @override
  final String type = 'template';
  
  @override
  final Map<String, String> attributes;
  
  @override
  final List<WxmlNode> children;
  
  @override
  String? get textContent => null;
  
  final String name;
  
  const WxmlTemplate({
    required this.name,
    this.attributes = const {},
    this.children = const [],
  });
}
