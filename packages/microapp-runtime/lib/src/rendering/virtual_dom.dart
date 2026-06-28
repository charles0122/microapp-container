import 'package:flutter/foundation.dart';

/// 虚拟 DOM 节点
class VNode {
  final String tag;
  final Map<String, dynamic> attrs;
  final List<VNode> children;
  final String? text;
  final String? key;
  final int? index;
  
  const VNode({
    required this.tag,
    this.attrs = const {},
    this.children = const [],
    this.text,
    this.key,
    this.index,
  });
  
  /// 创建元素节点
  factory VNode.element(String tag, {
    Map<String, dynamic>? attrs,
    List<VNode>? children,
    String? key,
    int? index,
  }) {
    return VNode(
      tag: tag,
      attrs: attrs ?? const {},
      children: children ?? const [],
      key: key,
      index: index,
    );
  }
  
  /// 创建文本节点
  factory VNode.text(String text, {String? key}) {
    return VNode(
      tag: 'text',
      text: text,
      key: key,
    );
  }
  
  /// 创建注释节点
  factory VNode.comment(String text) {
    return VNode(
      tag: '!--',
      text: text,
    );
  }
  
  /// 更新属性
  VNode copyWith({
    Map<String, dynamic>? attrs,
    List<VNode>? children,
    String? text,
    String? key,
    int? index,
  }) {
    return VNode(
      tag: tag,
      attrs: attrs ?? this.attrs,
      children: children ?? this.children,
      text: text ?? this.text,
      key: key ?? this.key,
      index: index ?? this.index,
    );
  }
  
  /// 是否为文本节点
  bool get isText => tag == 'text';
  
  /// 是否为注释节点
  bool get isComment => tag == '!--';
  
  /// 是否为元素节点
  bool get isElement => !isText && !isComment;
  
  /// 获取属性值
  T? getAttr<T>(String key, {T? defaultValue}) {
    return attrs[key] as T? ?? defaultValue;
  }
  
  /// 检查是否有属性
  bool hasAttr(String key) => attrs.containsKey(key);
  
  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! VNode) return false;
    return tag == other.tag && 
           key == other.key && 
           text == other.text &&
           mapEquals(attrs, other.attrs) &&
           listEquals(children, other.children);
  }
  
  @override
  int get hashCode => Object.hash(tag, key, text, Object.hashAll(attrs.keys), Object.hashAll(children));
  
  @override
  String toString() {
    if (isText) return 'VNode.text("$text")';
    if (isComment) return 'VNode.comment("$text")';
    return 'VNode.$tag(${attrs.keys.length} attrs, ${children.length} children)';
  }
}

/// 虚拟 DOM 树
class VDom {
  final VNode root;
  
  const VDom({required this.root});
  
  /// 对比新旧 VDOM，生成最小更新
  List<VdomPatch> diff(VNode oldTree, VNode newTree) {
    final patches = <VdomPatch>[];
    _diffRecursive(oldTree, newTree, patches, 0);
    return patches;
  }
  
  void _diffRecursive(VNode? oldNode, VNode? newNode, List<VdomPatch> patches, int index) {
    // 处理节点被删除的情况
    if (oldNode != null && newNode == null) {
      patches.add(PatchRemove(node: oldNode, index: index));
      return;
    }
    
    // 处理新节点的情况
    if (newNode != null && oldNode == null) {
      patches.add(PatchInsert(node: newNode, index: index));
      return;
    }
    
    if (oldNode == null || newNode == null) return;
    
    // 文本节点变化
    if (oldNode.isText && newNode.isText) {
      if (oldNode.text != newNode.text) {
        patches.add(PatchText(node: newNode, newText: newNode.text!, index: index));
      }
      return;
    }
    
    // 元素节点变化
    if (oldNode.tag != newNode.tag) {
      patches.add(PatchReplace(oldNode: oldNode, newNode: newNode, index: index));
      return;
    }
    
    // 属性变化
    final attrPatches = _diffAttributes(oldNode.attrs, newNode.attrs);
    if (attrPatches.isNotEmpty) {
      patches.add(PatchAttributes(node: newNode, attrs: attrPatches, index: index));
    }
    
    // 子节点变化
    _diffChildren(oldNode.children, newNode.children, patches, index);
  }
  
  Map<String, dynamic> _diffAttributes(Map<String, dynamic> oldAttrs, Map<String, dynamic> newAttrs) {
    final patches = <String, dynamic>{};
    
    // 检查修改和新增的属性
    for (final entry in newAttrs.entries) {
      if (!oldAttrs.containsKey(entry.key) || oldAttrs[entry.key] != entry.value) {
        patches[entry.key] = entry.value;
      }
    }
    
    // 检查删除的属性
    for (final key in oldAttrs.keys) {
      if (!newAttrs.containsKey(key)) {
        patches[key] = null; // null 表示删除
      }
    }
    
    return patches;
  }
  
  void _diffChildren(List<VNode> oldChildren, List<VNode> newChildren, List<VdomPatch> patches, int parentIndex) {
    final maxLength = oldChildren.length > newChildren.length ? oldChildren.length : newChildren.length;
    
    for (var i = 0; i < maxLength; i++) {
      final oldChild = i < oldChildren.length ? oldChildren[i] : null;
      final newChild = i < newChildren.length ? newChildren[i] : null;
      _diffRecursive(oldChild, newChild, patches, _computeIndex(parentIndex, i));
    }
  }
  
  int _computeIndex(int parentIndex, int childIndex) {
    return parentIndex * 16 + childIndex;
  }
  
  /// 将 VNode 树转换为 JSON 便于调试
  Map<String, dynamic> toJson() {
    return _nodeToJson(root);
  }
  
  Map<String, dynamic> _nodeToJson(VNode node) {
    if (node.isText) {
      return {
        'type': 'text',
        'text': node.text,
      };
    }
    
    if (node.isComment) {
      return {
        'type': 'comment',
        'text': node.text,
      };
    }
    
    return {
      'type': node.tag,
      'attrs': node.attrs,
      'children': node.children.map(_nodeToJson).toList(),
      if (node.key != null) 'key': node.key,
    };
  }
}

/// 补丁基类
abstract class VdomPatch {
  final VNode node;
  final int index;
  
  const VdomPatch({required this.node, required this.index});
}

/// 属性补丁
class PatchAttributes extends VdomPatch {
  final Map<String, dynamic> attrs;
  
  const PatchAttributes({
    required super.node,
    required this.attrs,
    required super.index,
  });
}

/// 子节点补丁
class PatchChildren extends VdomPatch {
  final List<VdomPatch> patches;
  
  const PatchChildren({
    required super.node,
    required this.patches,
    required super.index,
  });
}

/// 文本补丁
class PatchText extends VdomPatch {
  final String newText;
  
  const PatchText({
    required super.node,
    required this.newText,
    required super.index,
  });
}

/// 替换补丁
class PatchReplace extends VdomPatch {
  final VNode oldNode;
  
  const PatchReplace({
    required this.oldNode,
    required super.node,
    required super.index,
  });
}

/// 插入补丁
class PatchInsert extends VdomPatch {
  const PatchInsert({required super.node, required super.index});
}

/// 删除补丁
class PatchRemove extends VdomPatch {
  const PatchRemove({required super.node, required super.index});
}

/// 虚拟 DOM 构建器
class VDomBuilder {
  VNode? _root;
  VNode? _current;
  final List<VNode> _stack = [];
  
  /// 开始构建元素节点
  void startElement(String tag, {Map<String, dynamic>? attrs, String? key}) {
    final node = VNode.element(tag, attrs: attrs, key: key);
    
    if (_root == null) {
      _root = node;
    } else {
      _current!.children.add(node);
    }
    
    _stack.add(node);
    _current = node;
  }
  
  /// 结束当前元素节点
  void endElement() {
    if (_stack.length > 1) {
      _stack.removeLast();
      _current = _stack.last;
    }
  }
  
  /// 添加文本节点
  void addText(String text) {
    if (_current != null) {
      _current!.children.add(VNode.text(text));
    }
  }
  
  /// 获取构建完成的根节点
  VNode? build() => _root;
}

/// 虚拟 DOM 克隆工具
class VDomCloner {
  /// 深拷贝 VNode 树
  static VNode clone(VNode node) {
    return _cloneNode(node);
  }
  
  static VNode _cloneNode(VNode node) {
    return VNode(
      tag: node.tag,
      attrs: Map<String, dynamic>.from(node.attrs),
      children: node.children.map(_cloneNode).toList(),
      text: node.text,
      key: node.key,
      index: node.index,
    );
  }
}

/// 虚拟 DOM 查询工具
class VDomQuery {
  final VNode root;
  
  VDomQuery(this.root);
  
  /// 根据 key 查找节点
  VNode? findByKey(String key) {
    return _findByKeyRecursive(root, key);
  }
  
  VNode? _findByKeyRecursive(VNode node, String key) {
    if (node.key == key) return node;
    
    for (final child in node.children) {
      final found = _findByKeyRecursive(child, key);
      if (found != null) return found;
    }
    
    return null;
  }
  
  /// 根据 tag 查找所有节点
  List<VNode> findAllByTag(String tag) {
    final result = <VNode>[];
    _findAllByTagRecursive(root, tag, result);
    return result;
  }
  
  void _findAllByTagRecursive(VNode node, String tag, List<VNode> result) {
    if (node.tag == tag) result.add(node);
    
    for (final child in node.children) {
      _findAllByTagRecursive(child, tag, result);
    }
  }
  
  /// 根据 id 查找节点
  VNode? findById(String id) {
    return findAllByTag(id).firstWhere(
      (n) => n.attrs['id'] == id,
      orElse: () => findByKey(id) as VNode? ?? _findByIdInAttrs(root, id),
    );
  }
  
  VNode? _findByIdInAttrs(VNode node, String id) {
    if (node.attrs['id'] == id) return node;
    
    for (final child in node.children) {
      final found = _findByIdInAttrs(child, id);
      if (found != null) return found;
    }
    
    return null;
  }
}
