import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'virtual_dom.dart';

/// 组件映射器接口
/// 负责将 WXML 标签映射为 Flutter Widget
abstract class ComponentMapper {
  /// 将 VNode 映射为 Flutter Widget
  Widget mapToWidget(VNode node, BuildContext context, {
    Map<String, dynamic>? pageData,
    Function(String handlerName, Map<String, dynamic>? event)? onEvent,
  });
  
  /// 获取对应的 WXML 标签
  String get wxmlTag;
  
  /// 获取对应的 Flutter Widget 类型
  Type get widgetType;
}

/// 组件映射器注册表
class ComponentMapperRegistry {
  static final Map<String, ComponentMapper> _mappers = {};
  static bool _initialized = false;
  
  /// 注册默认组件
  static void registerDefaultComponents() {
    if (_initialized) return;
    
    // 基础组件
    register(ViewComponentMapper());
    register(TextComponentMapper());
    register(ImageComponentMapper());
    register(ButtonComponentMapper());
    register(InputComponentMapper());
    
    // 表单组件
    register(CheckboxComponentMapper());
    register(SwitchComponentMapper());
    register(RadioComponentMapper());
    register(RadioGroupComponentMapper());
    register(SliderComponentMapper());
    register(PickerComponentMapper());
    
    // 容器组件
    register(ScrollViewComponentMapper());
    register(SwiperComponentMapper());
    register(SwiperItemComponentMapper());
    register(NavigatorComponentMapper());
    register(BlockComponentMapper());
    
    // 展示组件
    register(IconComponentMapper());
    register(ProgressComponentMapper());
    register(RichTextComponentMapper());
    register(TextareaComponentMapper());
    
    // 媒体组件
    register(VideoComponentMapper());
    register(AudioComponentMapper());
    register(CameraComponentMapper());
    register(LivePlayerComponentMapper());
    
    // 功能组件
    register(CanvasComponentMapper());
    register(MapComponentMapper());
    register(WebViewComponentMapper());
    register(OpenDataComponentMapper());
    
    // 自定义组件
    register(SlotComponentMapper());
    
    _initialized = true;
  }
  
  /// 注册组件
  static void register(ComponentMapper mapper) {
    _mappers[mapper.wxmlTag] = mapper;
  }
  
  /// 获取组件映射器
  static ComponentMapper? get(String wxmlTag) {
    return _mappers[wxmlTag];
  }
  
  /// 检查是否有注册的组件
  static bool has(String wxmlTag) {
    return _mappers.containsKey(wxmlTag);
  }
  
  /// 获取所有注册的组件标签
  static Set<String> get registeredTags => _mappers.keys.toSet();
  
  /// 清除所有注册的组件
  static void clear() {
    _mappers.clear();
    _initialized = false;
  }
  
  /// 批量注册组件
  static void registerAll(List<ComponentMapper> mappers) {
    for (final mapper in mappers) {
      register(mapper);
    }
  }
}

/// 基础组件映射器
abstract class BaseComponentMapper implements ComponentMapper {
  @override
  Widget mapToWidget(VNode node, BuildContext context, {
    Map<String, dynamic>? pageData,
    Function(String handlerName, Map<String, dynamic>? event)? onEvent,
  }) {
    return buildWidget(node, context, pageData: pageData, onEvent: onEvent);
  }
  
  /// 构建 Widget
  Widget buildWidget(VNode node, BuildContext context, {
    Map<String, dynamic>? pageData,
    Function(String handlerName, Map<String, dynamic>? event)? onEvent,
  });
  
  /// 解析样式
  @protected
  BoxDecoration? parseDecoration(Map<String, dynamic> style) {
    if (style.isEmpty) return null;
    
    final decorations = <Decoration>[];
    
    // 背景色
    if (style.containsKey('background-color')) {
      decorations.add(BoxDecoration(
        color: _parseColor(style['background-color']),
      ));
    }
    
    // 边框
    if (style.containsKey('border')) {
      final borderColor = _parseColor(style['border-color'] ?? '#000000');
      final borderWidth = _parseDouble(style['border-width'] ?? 0);
      decorations.add(BoxDecoration(
        border: Border.all(color: borderColor, width: borderWidth),
      ));
    }
    
    // 圆角
    if (style.containsKey('border-radius')) {
      decorations.add(BoxDecoration(
        borderRadius: BorderRadius.circular(_parseDouble(style['border-radius'])),
      ));
    }
    
    if (decorations.isEmpty) return null;
    
    if (decorations.length == 1) {
      return decorations.first is BoxDecoration 
          ? decorations.first as BoxDecoration
          : BoxDecoration(color: Colors.transparent);
    }
    
    return decorations.last as BoxDecoration;
  }
  
  /// 解析内边距
  @protected
  EdgeInsets? parsePadding(Map<String, dynamic> style) {
    if (style.containsKey('padding')) {
      return _parseEdgeInsets(style['padding']);
    }
    
    double? top, right, bottom, left;
    if (style.containsKey('padding-top')) top = _parseDouble(style['padding-top']);
    if (style.containsKey('padding-right')) right = _parseDouble(style['padding-right']);
    if (style.containsKey('padding-bottom')) bottom = _parseDouble(style['padding-bottom']);
    if (style.containsKey('padding-left')) left = _parseDouble(style['padding-left']);
    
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
  
  /// 解析外边距
  @protected
  EdgeInsets? parseMargin(Map<String, dynamic> style) {
    if (style.containsKey('margin')) {
      return _parseEdgeInsets(style['margin']);
    }
    
    double? top, right, bottom, left;
    if (style.containsKey('margin-top')) top = _parseDouble(style['margin-top']);
    if (style.containsKey('margin-right')) right = _parseDouble(style['margin-right']);
    if (style.containsKey('margin-bottom')) bottom = _parseDouble(style['margin-bottom']);
    if (style.containsKey('margin-left')) left = _parseDouble(style['margin-left']);
    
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
  
  EdgeInsets _parseEdgeInsets(dynamic value) {
    if (value is num) {
      return EdgeInsets.all(value.toDouble());
    }
    if (value is String) {
      final parts = value.split(RegExp(r'[,\s]+'));
      if (parts.length == 1) {
        return EdgeInsets.all(_parseDouble(parts[0]));
      } else if (parts.length == 2) {
        return EdgeInsets.symmetric(
          vertical: _parseDouble(parts[0]),
          horizontal: _parseDouble(parts[1]),
        );
      } else if (parts.length == 4) {
        return EdgeInsets.only(
          top: _parseDouble(parts[0]),
          right: _parseDouble(parts[1]),
          bottom: _parseDouble(parts[2]),
          left: _parseDouble(parts[3]),
        );
      }
    }
    return EdgeInsets.zero;
  }
  
  double _parseDouble(dynamic value) {
    if (value is num) return value.toDouble();
    if (value is String) {
      return double.tryParse(value) ?? 0;
    }
    return 0;
  }
  
  Color _parseColor(String? colorStr) {
    if (colorStr == null || colorStr.isEmpty) return Colors.transparent;
    if (colorStr.startsWith('#')) {
      final hex = colorStr.substring(1);
      if (hex.length == 6) {
        return Color(int.parse('FF$hex', radix: 16));
      } else if (hex.length == 8) {
        return Color(int.parse(hex, radix: 16));
      }
    }
    return Colors.transparent;
  }
  
  /// 解析尺寸
  @protected
  Size? parseSize(Map<String, dynamic> style) {
    double? width, height;
    
    if (style.containsKey('width')) {
      width = _parseDouble(style['width']);
      if (width > 0) width = null; // 需要处理单位转换
    }
    if (style.containsKey('height')) {
      height = _parseDouble(style['height']);
      if (height > 0) height = null;
    }
    
    if (width != null || height != null) {
      return Size(width ?? double.infinity, height ?? double.infinity);
    }
    return null;
  }
}

/// View 组件映射器
class ViewComponentMapper extends BaseComponentMapper {
  @override
  String get wxmlTag => 'view';
  
  @override
  Type get widgetType => Container;
  
  @override
  Widget buildWidget(VNode node, BuildContext context, {
    Map<String, dynamic>? pageData,
    Function(String handlerName, Map<String, dynamic>? event)? onEvent,
  }) {
    final style = node.attrs['style'] as Map<String, dynamic>? ?? {};
    final children = _buildChildren(node.children, context, pageData: pageData, onEvent: onEvent);
    
    // 解析 flexbox 属性
    final display = style['display'] as String?;
    final flexDirection = _parseFlexDirection(style['flex-direction'] as String?);
    final mainAxisAlignment = _parseMainAxisAlignment(style['justify-content'] as String?);
    final crossAxisAlignment = _parseCrossAxisAlignment(style['align-items'] as String?);
    
    Widget child;
    
    if (display == 'flex' || flexDirection != null || mainAxisAlignment != null) {
      // Flex 布局
      child = Flex(
        direction: flexDirection ?? Axis.vertical,
        mainAxisAlignment: mainAxisAlignment ?? MainAxisAlignment.start,
        crossAxisAlignment: crossAxisAlignment ?? CrossAxisAlignment.start,
        children: children.isEmpty ? [const SizedBox()] : children,
      );
    } else if (children.isEmpty) {
      child = const SizedBox();
    } else if (children.length == 1) {
      child = children.first;
    } else {
      child = Column(
        mainAxisSize: MainAxisSize.min,
        children: children,
      );
    }
    
    final margin = parseMargin(style);
    final padding = parsePadding(style);
    final decoration = parseDecoration(style);
    
    return Container(
      key: node.key != null ? Key(node.key!) : null,
      margin: margin,
      padding: padding,
      decoration: decoration,
      child: child,
    );
  }
  
  List<Widget> _buildChildren(List<VNode> children, BuildContext context, {
    Map<String, dynamic>? pageData,
    Function(String handlerName, Map<String, dynamic>? event)? onEvent,
  }) {
    return children.map((child) {
      final mapper = ComponentMapperRegistry.get(child.tag);
      if (mapper != null) {
        return mapper.mapToWidget(child, context, pageData: pageData, onEvent: onEvent);
      }
      return _buildDefaultWidget(child, context, pageData: pageData, onEvent: onEvent);
    }).toList();
  }
  
  Widget _buildDefaultWidget(VNode node, BuildContext context, {
    Map<String, dynamic>? pageData,
    Function(String handlerName, Map<String, dynamic>? event)? onEvent,
  }) {
    final children = node.children.map((child) {
      final mapper = ComponentMapperRegistry.get(child.tag);
      if (mapper != null) {
        return mapper.mapToWidget(child, context, pageData: pageData, onEvent: onEvent);
      }
      return _buildDefaultWidget(child, context, pageData: pageData, onEvent: onEvent);
    }).toList();
    
    return Container(
      key: node.key != null ? Key(node.key!) : null,
      children: children.isEmpty ? null : children,
    );
  }
  
  Axis _parseFlexDirection(String? value) {
    switch (value) {
      case 'row': return Axis.horizontal;
      case 'column': return Axis.vertical;
      case 'row-reverse': return Axis.horizontal;
      case 'column-reverse': return Axis.vertical;
      default: return Axis.vertical;
    }
  }
  
  MainAxisAlignment _parseMainAxisAlignment(String? value) {
    switch (value) {
      case 'flex-start': return MainAxisAlignment.start;
      case 'center': return MainAxisAlignment.center;
      case 'flex-end': return MainAxisAlignment.end;
      case 'space-between': return MainAxisAlignment.spaceBetween;
      case 'space-around': return MainAxisAlignment.spaceAround;
      case 'space-evenly': return MainAxisAlignment.spaceEvenly;
      default: return MainAxisAlignment.start;
    }
  }
  
  CrossAxisAlignment _parseCrossAxisAlignment(String? value) {
    switch (value) {
      case 'stretch': return CrossAxisAlignment.stretch;
      case 'flex-start': return CrossAxisAlignment.start;
      case 'flex-end': return CrossAxisAlignment.end;
      case 'center': return CrossAxisAlignment.center;
      case 'baseline': return CrossAxisAlignment.baseline;
      default: return CrossAxisAlignment.start;
    }
  }
}

/// Text 组件映射器
class TextComponentMapper extends BaseComponentMapper {
  @override
  String get wxmlTag => 'text';
  
  @override
  Type get widgetType => Text;
  
  @override
  Widget buildWidget(VNode node, BuildContext context, {
    Map<String, dynamic>? pageData,
    Function(String handlerName, Map<String, dynamic>? event)? onEvent,
  }) {
    final style = node.attrs['style'] as Map<String, dynamic>? ?? {};
    
    return Text(
      node.text ?? '',
      key: node.key != null ? Key(node.key!) : null,
      style: _parseTextStyle(style),
      textAlign: _parseTextAlign(style['text-align'] as String?),
    );
  }
  
  TextStyle _parseTextStyle(Map<String, dynamic> style) {
    final color = _parseColor(style['color'] as String? ?? '#000000');
    final fontSize = _parseDouble(style['font-size'] ?? 14);
    final fontWeight = _parseFontWeight(style['font-weight'] as String?);
    
    return TextStyle(
      color: color,
      fontSize: fontSize,
      fontWeight: fontWeight,
      decoration: _parseTextDecoration(style['text-decoration'] as String?),
      letterSpacing: _parseDouble(style['letter-spacing']),
      height: _parseDouble(style['line-height']),
    );
  }
  
  FontWeight? _parseFontWeight(String? value) {
    switch (value) {
      case 'bold': return FontWeight.bold;
      case 'normal': return FontWeight.normal;
      case '100': return FontWeight.w100;
      case '200': return FontWeight.w200;
      case '300': return FontWeight.w300;
      case '400': return FontWeight.w400;
      case '500': return FontWeight.w500;
      case '600': return FontWeight.w600;
      case '700': return FontWeight.w700;
      case '800': return FontWeight.w800;
      case '900': return FontWeight.w900;
      default: return FontWeight.normal;
    }
  }
  
  TextDecoration? _parseTextDecoration(String? value) {
    switch (value) {
      case 'underline': return TextDecoration.underline;
      case 'line-through': return TextDecoration.lineThrough;
      case 'overline': return TextDecoration.overline;
      case 'none': return TextDecoration.none;
      default: return null;
    }
  }
  
  TextAlign _parseTextAlign(String? value) {
    switch (value) {
      case 'left': return TextAlign.left;
      case 'right': return TextAlign.right;
      case 'center': return TextAlign.center;
      case 'justify': return TextAlign.justify;
      case 'start': return TextAlign.start;
      case 'end': return TextAlign.end;
      default: return TextAlign.start;
    }
  }
}

/// Image 组件映射器
class ImageComponentMapper extends BaseComponentMapper {
  @override
  String get wxmlTag => 'image';
  
  @override
  Type get widgetType => Image;
  
  @override
  Widget buildWidget(VNode node, BuildContext context, {
    Map<String, dynamic>? pageData,
    Function(String handlerName, Map<String, dynamic>? event)? onEvent,
  }) {
    final src = node.attrs['src'] as String? ?? '';
    final style = node.attrs['style'] as Map<String, dynamic>? ?? {};
    
    return Image.network(
      src,
      key: node.key != null ? Key(node.key!) : null,
      width: _parseDouble(style['width']),
      height: _parseDouble(style['height']),
      fit: _parseBoxFit(style['object-fit'] as String?),
      errorBuilder: (context, error, stackTrace) {
        return Container(
          width: _parseDouble(style['width']),
          height: _parseDouble(style['height']),
          color: Colors.grey[200],
          child: const Icon(Icons.broken_image, color: Colors.grey),
        );
      },
      loadingBuilder: (context, child, loadingProgress) {
        if (loadingProgress == null) return child;
        return Container(
          width: _parseDouble(style['width']),
          height: _parseDouble(style['height']),
          color: Colors.grey[100],
          child: const Center(child: CircularProgressIndicator()),
        );
      },
    );
  }
  
  BoxFit _parseBoxFit(String? value) {
    switch (value) {
      case 'fill': return BoxFit.fill;
      case 'contain': return BoxFit.contain;
      case 'cover': return BoxFit.cover;
      case 'fitWidth': return BoxFit.fitWidth;
      case 'fitHeight': return BoxFit.fitHeight;
      case 'scaleDown': return BoxFit.scaleDown;
      default: return BoxFit.contain;
    }
  }
}

/// Button 组件映射器
class ButtonComponentMapper extends BaseComponentMapper {
  @override
  String get wxmlTag => 'button';
  
  @override
  Type get widgetType => ElevatedButton;
  
  @override
  Widget buildWidget(VNode node, BuildContext context, {
    Map<String, dynamic>? pageData,
    Function(String handlerName, Map<String, dynamic>? event)? onEvent,
  }) {
    final style = node.attrs['style'] as Map<String, dynamic>? ?? {};
    final disabled = node.attrs['disabled'] == 'true';
    final loading = node.attrs['loading'] == 'true';
    final buttonType = node.attrs['type'] as String?;
    
    return ElevatedButton(
      key: node.key != null ? Key(node.key!) : null,
      onPressed: disabled || loading ? null : () {
        onEvent?.call('tap', {
          'target': {'id': node.attrs['id'], 'dataset': node.attrs},
        });
      },
      style: ElevatedButton.styleFrom(
        backgroundColor: _parseButtonColor(buttonType),
        foregroundColor: Colors.white,
        padding: parsePadding(style),
      ),
      child: loading 
          ? const SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
            )
          : _buildContent(node.children, context, pageData: pageData, onEvent: onEvent),
    );
  }
  
  Color _parseButtonColor(String? type) {
    switch (type) {
      case 'primary': return Colors.blue;
      case 'default': return Colors.grey;
      case 'warn': return Colors.red;
      default: return Colors.blue;
    }
  }
  
  Widget _buildContent(List<VNode> children, BuildContext context, {
    Map<String, dynamic>? pageData,
    Function(String handlerName, Map<String, dynamic>? event)? onEvent,
  }) {
    if (children.isEmpty) return const Text('');
    
    if (children.length == 1 && children.first.isText) {
      return Text(children.first.text ?? '');
    }
    
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: children.map((child) {
        final mapper = ComponentMapperRegistry.get(child.tag);
        if (mapper != null) {
          return mapper.mapToWidget(child, context, pageData: pageData, onEvent: onEvent);
        }
        return Text(child.text ?? '');
      }).toList(),
    );
  }
}

/// Input 组件映射器
class InputComponentMapper extends BaseComponentMapper {
  @override
  String get wxmlTag => 'input';
  
  @override
  Type get widgetType => TextField;
  
  @override
  Widget buildWidget(VNode node, BuildContext context, {
    Map<String, dynamic>? pageData,
    Function(String handlerName, Map<String, dynamic>? event)? onEvent,
  }) {
    final style = node.attrs['style'] as Map<String, dynamic>? ?? {};
    final disabled = node.attrs['disabled'] == 'true';
    final password = node.attrs['password'] == 'true';
    final placeholder = node.attrs['placeholder'] ?? '';
    final value = node.attrs['value'] as String? ?? '';
    final inputType = _parseInputType(node.attrs['type'] as String?);
    
    return TextField(
      key: node.key != null ? Key(node.key!) : null,
      controller: TextEditingController(text: value),
      enabled: !disabled,
      obscureText: password,
      keyboardType: inputType,
      decoration: InputDecoration(
        hintText: placeholder,
        border: const OutlineInputBorder(),
        contentPadding: parsePadding(style),
      ),
      onChanged: (text) {
        onEvent?.call('input', {
          'value': text,
          'cursor': text.length,
        });
      },
      onSubmitted: (text) {
        onEvent?.call('confirm', {'value': text});
      },
    );
  }
  
  TextInputType _parseInputType(String? type) {
    switch (type) {
      case 'text': return TextInputType.text;
      case 'number': return TextInputType.number;
      case 'digit': return TextInputType.number;
      case 'phone': return TextInputType.phone;
      case 'email': return TextInputType.emailAddress;
      case 'url': return TextInputType.url;
      case 'password': return TextInputType.visiblePassword;
      case 'datetime': return TextInputType.datetime;
      case 'date': return TextInputType.datetime;
      case 'time': return TextInputType.datetime;
      default: return TextInputType.text;
    }
  }
}

/// Checkbox 组件映射器
class CheckboxComponentMapper extends BaseComponentMapper {
  @override
  String get wxmlTag => 'checkbox';
  
  @override
  Type get widgetType => Checkbox;
  
  @override
  Widget buildWidget(VNode node, BuildContext context, {
    Map<String, dynamic>? pageData,
    Function(String handlerName, Map<String, dynamic>? event)? onEvent,
  }) {
    final checked = node.attrs['checked'] == 'true';
    final disabled = node.attrs['disabled'] == 'true';
    final value = node.attrs['value'] as String? ?? '';
    
    return Checkbox(
      key: node.key != null ? Key(node.key!) : null,
      value: checked,
      onChanged: disabled ? null : (val) {
        onEvent?.call('change', {
          'value': val == true,
          'detail': {'value': value},
        });
      },
    );
  }
}

/// Switch 组件映射器
class SwitchComponentMapper extends BaseComponentMapper {
  @override
  String get wxmlTag => 'switch';
  
  @override
  Type get widgetType => Switch;
  
  @override
  Widget buildWidget(VNode node, BuildContext context, {
    Map<String, dynamic>? pageData,
    Function(String handlerName, Map<String, dynamic>? event)? onEvent,
  }) {
    final checked = node.attrs['checked'] == 'true';
    final disabled = node.attrs['disabled'] == 'true';
    final color = _parseColor(node.attrs['color'] as String? ?? '#07C160');
    
    return Switch(
      key: node.key != null ? Key(node.key!) : null,
      value: checked,
      activeColor: color,
      onChanged: disabled ? null : (val) {
        onEvent?.call('change', {'value': val});
      },
    );
  }
}

/// Radio 组件映射器
class RadioComponentMapper extends BaseComponentMapper {
  @override
  String get wxmlTag => 'radio';
  
  @override
  Type get widgetType => Radio;
  
  @override
  Widget buildWidget(VNode node, BuildContext context, {
    Map<String, dynamic>? pageData,
    Function(String handlerName, Map<String, dynamic>? event)? onEvent,
  }) {
    final checked = node.attrs['checked'] == 'true';
    final disabled = node.attrs['disabled'] == 'true';
    final value = node.attrs['value'] as String? ?? '';
    
    return Radio(
      key: node.key != null ? Key(node.key!) : null,
      value: value,
      groupValue: node.attrs['groupValue'],
      onChanged: disabled ? null : (val) {
        onEvent?.call('change', {'value': val});
      },
    );
  }
}

/// RadioGroup 组件映射器
class RadioGroupComponentMapper extends BaseComponentMapper {
  @override
  String get wxmlTag => 'radio-group';
  
  @override
  Type get widgetType => Column;
  
  @override
  Widget buildWidget(VNode node, BuildContext context, {
    Map<String, dynamic>? pageData,
    Function(String handlerName, Map<String, dynamic>? event)? onEvent,
  }) {
    final children = node.children.map((child) {
      if (child.tag == 'radio') {
        return RadioComponentMapper().buildWidget(
          child.copyWith(attrs: {...child.attrs, 'groupValue': node.attrs['value']}),
          context,
          pageData: pageData,
          onEvent: onEvent,
        );
      }
      return const SizedBox();
    }).toList();
    
    return Column(
      key: node.key != null ? Key(node.key!) : null,
      children: children,
    );
  }
}

/// Slider 组件映射器
class SliderComponentMapper extends BaseComponentMapper {
  @override
  String get wxmlTag => 'slider';
  
  @override
  Type get widgetType => Slider;
  
  @override
  Widget buildWidget(VNode node, BuildContext context, {
    Map<String, dynamic>? pageData,
    Function(String handlerName, Map<String, dynamic>? event)? onEvent,
  }) {
    final value = _parseDouble(node.attrs['value'] ?? 0);
    final min = _parseDouble(node.attrs['min'] ?? 0);
    final max = _parseDouble(node.attrs['max'] ?? 100);
    final step = _parseDouble(node.attrs['step'] ?? 1);
    final disabled = node.attrs['disabled'] == 'true';
    final color = _parseColor(node.attrs['color'] as String? ?? '#07C160');
    
    return Slider(
      key: node.key != null ? Key(node.key!) : null,
      value: value.clamp(min, max),
      min: min,
      max: max,
      divisions: ((max - min) / step).round(),
      activeColor: color,
      onChanged: disabled ? null : (val) {
        onEvent?.call('change', {'value': val});
      },
    );
  }
}

/// Picker 组件映射器
class PickerComponentMapper extends BaseComponentMapper {
  @override
  String get wxmlTag => 'picker';
  
  @override
  Type get widgetType => DropdownButton;
  
  @override
  Widget buildWidget(VNode node, BuildContext context, {
    Map<String, dynamic>? pageData,
    Function(String handlerName, Map<String, dynamic>? event)? onEvent,
  }) {
    final mode = node.attrs['mode'] as String? ?? 'selector';
    final value = node.attrs['value'] as String?;
    final range = (node.attrs['range'] as String?)?.split(',') ?? [];
    final disabled = node.attrs['disabled'] == 'true';
    
    return GestureDetector(
      key: node.key != null ? Key(node.key!) : null,
      onTap: disabled ? null : () {
        onEvent?.call('tap', {});
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey),
          borderRadius: BorderRadius.circular(4),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(range.isNotEmpty && value != null 
                ? range[int.tryParse(value) ?? 0] 
                : '请选择'),
            const Icon(Icons.arrow_drop_down),
          ],
        ),
      ),
    );
  }
}

/// ScrollView 组件映射器
class ScrollViewComponentMapper extends BaseComponentMapper {
  @override
  String get wxmlTag => 'scroll-view';
  
  @override
  Type get widgetType => SingleChildScrollView;
  
  @override
  Widget buildWidget(VNode node, BuildContext context, {
    Map<String, dynamic>? pageData,
    Function(String handlerName, Map<String, dynamic>? event)? onEvent,
  }) {
    final style = node.attrs['style'] as Map<String, dynamic>? ?? {};
    final scrollX = node.attrs['scroll-x'] == 'true';
    final scrollY = node.attrs['scroll-y'] == 'true';
    final enhanced = node.attrs['enhanced'] == 'true';
    
    final children = node.children.map((child) {
      final mapper = ComponentMapperRegistry.get(child.tag);
      if (mapper != null) {
        return mapper.mapToWidget(child, context, pageData: pageData, onEvent: onEvent);
      }
      return const SizedBox();
    }).toList();
    
    return SingleChildScrollView(
      key: node.key != null ? Key(node.key!) : null,
      scrollDirection: scrollX ? Axis.horizontal : Axis.vertical,
      child: scrollX 
          ? Row(children: children)
          : Column(children: children),
    );
  }
}

/// Swiper 组件映射器
class SwiperComponentMapper extends BaseComponentMapper {
  @override
  String get wxmlTag => 'swiper';
  
  @override
  Type get widgetType => PageView;
  
  @override
  Widget buildWidget(VNode node, BuildContext context, {
    Map<String, dynamic>? pageData,
    Function(String handlerName, Map<String, dynamic>? event)? onEvent,
  }) {
    final indicatorDots = node.attrs['indicator-dots'] != 'false';
    final autoplay = node.attrs['autoplay'] == 'true';
    final interval = int.tryParse(node.attrs['interval'] as String? ?? '5000') ?? 5000;
    final circular = node.attrs['circular'] == 'true';
    
    final children = node.children.map((child) {
      final mapper = ComponentMapperRegistry.get(child.tag);
      if (mapper != null) {
        return mapper.mapToWidget(child, context, pageData: pageData, onEvent: onEvent);
      }
      return const SizedBox();
    }).toList();
    
    return Column(
      key: node.key != null ? Key(node.key!) : null,
      children: [
        Expanded(
          child: PageView.builder(
            scrollDirection: Axis.horizontal,
            reverse: circular,
            children: children.isEmpty ? [const SizedBox()] : children,
          ),
        ),
        if (indicatorDots && children.length > 1)
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(
              children.length,
              (index) => Container(
                margin: const EdgeInsets.symmetric(horizontal: 2),
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.grey[400],
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// SwiperItem 组件映射器
class SwiperItemComponentMapper extends BaseComponentMapper {
  @override
  String get wxmlTag => 'swiper-item';
  
  @override
  Type get widgetType => SizedBox;
  
  @override
  Widget buildWidget(VNode node, BuildContext context, {
    Map<String, dynamic>? pageData,
    Function(String handlerName, Map<String, dynamic>? event)? onEvent,
  }) {
    final children = node.children.map((child) {
      final mapper = ComponentMapperRegistry.get(child.tag);
      if (mapper != null) {
        return mapper.mapToWidget(child, context, pageData: pageData, onEvent: onEvent);
      }
      return const SizedBox();
    }).toList();
    
    return SizedBox(
      key: node.key != null ? Key(node.key!) : null,
      child: children.isEmpty ? null : children.first,
    );
  }
}

/// Navigator 组件映射器
class NavigatorComponentMapper extends BaseComponentMapper {
  @override
  String get wxmlTag => 'navigator';
  
  @override
  Type get widgetType => GestureDetector;
  
  @override
  Widget buildWidget(VNode node, BuildContext context, {
    Map<String, dynamic>? pageData,
    Function(String handlerName, Map<String, dynamic>? event)? onEvent,
  }) {
    final url = node.attrs['url'] as String? ?? '';
    final openType = node.attrs['open-type'] as String? ?? 'navigate';
    final delta = int.tryParse(node.attrs['delta'] as String? ?? '1') ?? 1;
    
    final children = node.children.map((child) {
      final mapper = ComponentMapperRegistry.get(child.tag);
      if (mapper != null) {
        return mapper.mapToWidget(child, context, pageData: pageData, onEvent: onEvent);
      }
      return const SizedBox();
    }).toList();
    
    return GestureDetector(
      key: node.key != null ? Key(node.key!) : null,
      onTap: () {
        onEvent?.call('tap', {'url': url, 'openType': openType, 'delta': delta});
      },
      child: children.isEmpty ? const SizedBox() : children.first,
    );
  }
}

/// Block 组件映射器
class BlockComponentMapper extends BaseComponentMapper {
  @override
  String get wxmlTag => 'block';
  
  @override
  Type get widgetType => SizedBox;
  
  @override
  Widget buildWidget(VNode node, BuildContext context, {
    Map<String, dynamic>? pageData,
    Function(String handlerName, Map<String, dynamic>? event)? onEvent,
  }) {
    final children = node.children.map((child) {
      final mapper = ComponentMapperRegistry.get(child.tag);
      if (mapper != null) {
        return mapper.mapToWidget(child, context, pageData: pageData, onEvent: onEvent);
      }
      return const SizedBox();
    }).toList();
    
    return SizedBox(
      key: node.key != null ? Key(node.key!) : null,
      child: children.length == 1 ? children.first : Column(children: children),
    );
  }
}

/// Icon 组件映射器
class IconComponentMapper extends BaseComponentMapper {
  @override
  String get wxmlTag => 'icon';
  
  @override
  Type get widgetType => Icon;
  
  @override
  Widget buildWidget(VNode node, BuildContext context, {
    Map<String, dynamic>? pageData,
    Function(String handlerName, Map<String, dynamic>? event)? onEvent,
  }) {
    final type = node.attrs['type'] as String? ?? 'success';
    final size = _parseDouble(node.attrs['size'] ?? 23);
    final color = _parseColor(node.attrs['color'] as String? ?? '#000000');
    
    return Icon(
      _getIconData(type),
      key: node.key != null ? Key(node.key!) : null,
      size: size,
      color: color,
    );
  }
  
  IconData _getIconData(String type) {
    switch (type) {
      case 'success': return Icons.check_circle;
      case 'success_no_circle': return Icons.check_circle_outline;
      case 'info': return Icons.info;
      case 'warn': return Icons.warning;
      case 'waiting': return Icons.schedule;
      case 'cancel': return Icons.close;
      case 'download': return Icons.download;
      case 'search': return Icons.search;
      case 'clear': return Icons.clear;
      case 'close': return Icons.close;
      case 'arrow_left': return Icons.arrow_back;
      case 'arrow_right': return Icons.arrow_forward;
      case 'arrow_up': return Icons.arrow_upward;
      case 'arrow_down': return Icons.arrow_downward;
      default: return Icons.help_outline;
    }
  }
}

/// Progress 组件映射器
class ProgressComponentMapper extends BaseComponentMapper {
  @override
  String get wxmlTag => 'progress';
  
  @override
  Type get widgetType => LinearProgressIndicator;
  
  @override
  Widget buildWidget(VNode node, BuildContext context, {
    Map<String, dynamic>? pageData,
    Function(String handlerName, Map<String, dynamic>? event)? onEvent,
  }) {
    final percent = _parseDouble(node.attrs['percent'] ?? 0).clamp(0, 100);
    final showInfo = node.attrs['show-info'] == 'true';
    final strokeWidth = _parseDouble(node.attrs['stroke-width'] ?? 6);
    final color = _parseColor(node.attrs['color'] as String? ?? '#07C160');
    final backgroundColor = _parseColor(node.attrs['background-color'] as String? ?? '#EBEEF5');
    final activeColor = node.attrs['active-color'] as String?;
    
    return Column(
      key: node.key != null ? Key(node.key!) : null,
      mainAxisSize: MainAxisSize.min,
      children: [
        LinearProgressIndicator(
          value: percent / 100,
          minHeight: strokeWidth,
          backgroundColor: backgroundColor,
          valueColor: AlwaysStoppedAnimation(activeColor != null ? _parseColor(activeColor) : color),
        ),
        if (showInfo)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text('${percent.toInt()}%'),
          ),
      ],
    );
  }
}

/// RichText 组件映射器
class RichTextComponentMapper extends BaseComponentMapper {
  @override
  String get wxmlTag => 'rich-text';
  
  @override
  Type get widgetType => RichText;
  
  @override
  Widget buildWidget(VNode node, BuildContext context, {
    Map<String, dynamic>? pageData,
    Function(String handlerName, Map<String, dynamic>? event)? onEvent,
  }) {
    final nodes = _parseNodes(node.attrs['nodes'] as String? ?? '');
    
    return RichText(
      key: node.key != null ? Key(node.key!) : null,
      text: TextSpan(
        style: const TextStyle(color: Colors.black, fontSize: 14),
        children: nodes,
      ),
    );
  }
  
  List<TextSpan> _parseNodes(String nodesStr) {
    final spans = <TextSpan>[];
    
    // 简单的节点解析，实际应该解析更复杂的结构
    final pattern = RegExp(r'<(\w+)([^>]*)>([^<]*)</\1>');
    for (final match in pattern.allMatches(nodesStr)) {
      final tag = match.group(1);
      final attrs = match.group(2) ?? '';
      final text = match.group(3) ?? '';
      
      spans.add(TextSpan(
        text: text,
        style: _parseInlineStyle(attrs),
      ));
    }
    
    if (spans.isEmpty && nodesStr.isNotEmpty) {
      spans.add(TextSpan(text: nodesStr));
    }
    
    return spans;
  }
  
  TextStyle _parseInlineStyle(String styleStr) {
    final style = <String, dynamic>{};
    final pattern = RegExp(r'(\w+):\s*([^;]+)');
    for (final match in pattern.allMatches(styleStr)) {
      style[match.group(1)!] = match.group(2)!.trim();
    }
    
    return TextStyle(
      color: _parseColor(style['color'] as String? ?? '#000000'),
      fontSize: _parseDouble(style['font-size'] ?? 14),
      fontWeight: _parseFontWeight(style['font-weight'] as String?),
    );
  }
  
  FontWeight? _parseFontWeight(String? value) {
    if (value == 'bold') return FontWeight.bold;
    return FontWeight.normal;
  }
}

/// Textarea 组件映射器
class TextareaComponentMapper extends BaseComponentMapper {
  @override
  String get wxmlTag => 'textarea';
  
  @override
  Type get widgetType => TextField;
  
  @override
  Widget buildWidget(VNode node, BuildContext context, {
    Map<String, dynamic>? pageData,
    Function(String handlerName, Map<String, dynamic>? event)? onEvent,
  }) {
    final style = node.attrs['style'] as Map<String, dynamic>? ?? {};
    final disabled = node.attrs['disabled'] == 'true';
    final placeholder = node.attrs['placeholder'] ?? '';
    final value = node.attrs['value'] as String? ?? '';
    final maxLength = int.tryParse(node.attrs['maxlength'] as String? ?? '-1') ?? -1;
    final autoHeight = node.attrs['auto-height'] == 'true';
    
    return TextField(
      key: node.key != null ? Key(node.key!) : null,
      controller: TextEditingController(text: value),
      enabled: !disabled,
      maxLines: autoHeight ? null : (int.tryParse(style['rows'] as String? ?? '3') ?? 3),
      maxLength: maxLength > 0 ? maxLength : null,
      decoration: InputDecoration(
        hintText: placeholder,
        border: const OutlineInputBorder(),
        contentPadding: parsePadding(style),
      ),
      onChanged: (text) {
        onEvent?.call('input', {'value': text});
      },
    );
  }
}

/// Video 组件映射器
class VideoComponentMapper extends BaseComponentMapper {
  @override
  String get wxmlTag => 'video';
  
  @override
  Type get widgetType => Container;
  
  @override
  Widget buildWidget(VNode node, BuildContext context, {
    Map<String, dynamic>? pageData,
    Function(String handlerName, Map<String, dynamic>? event)? onEvent,
  }) {
    final src = node.attrs['src'] as String? ?? '';
    final style = node.attrs['style'] as Map<String, dynamic>? ?? {};
    final controls = node.attrs['controls'] != 'false';
    final autoplay = node.attrs['autoplay'] == 'true';
    final loop = node.attrs['loop'] == 'true';
    
    return Container(
      key: node.key != null ? Key(node.key!) : null,
      width: _parseDouble(style['width']),
      height: _parseDouble(style['height']),
      color: Colors.black,
      child: Center(
        child: Icon(
          Icons.play_circle_outline,
          color: Colors.white,
          size: 48,
        ),
      ),
    );
  }
}

/// Audio 组件映射器
class AudioComponentMapper extends BaseComponentMapper {
  @override
  String get wxmlTag => 'audio';
  
  @override
  Type get widgetType => IconButton;
  
  @override
  Widget buildWidget(VNode node, BuildContext context, {
    Map<String, dynamic>? pageData,
    Function(String handlerName, Map<String, dynamic>? event)? onEvent,
  }) {
    final src = node.attrs['src'] as String? ?? '';
    final controls = node.attrs['controls'] != 'false';
    
    return IconButton(
      key: node.key != null ? Key(node.key!) : null,
      icon: const Icon(Icons.audiotrack),
      onPressed: () {
        onEvent?.call('tap', {'src': src});
      },
    );
  }
}

/// Camera 组件映射器
class CameraComponentMapper extends BaseComponentMapper {
  @override
  String get wxmlTag => 'camera';
  
  @override
  Type get widgetType => Container;
  
  @override
  Widget buildWidget(VNode node, BuildContext context, {
    Map<String, dynamic>? pageData,
    Function(String handlerName, Map<String, dynamic>? event)? onEvent,
  }) {
    final style = node.attrs['style'] as Map<String, dynamic>? ?? {};
    
    return Container(
      key: node.key != null ? Key(node.key!) : null,
      width: _parseDouble(style['width']),
      height: _parseDouble(style['height']),
      color: Colors.grey[800],
      child: const Center(
        child: Icon(Icons.camera_alt, color: Colors.white, size: 48),
      ),
    );
  }
}

/// LivePlayer 组件映射器
class LivePlayerComponentMapper extends BaseComponentMapper {
  @override
  String get wxmlTag => 'live-player';
  
  @override
  Type get widgetType => Container;
  
  @override
  Widget buildWidget(VNode node, BuildContext context, {
    Map<String, dynamic>? pageData,
    Function(String handlerName, Map<String, dynamic>? event)? onEvent,
  }) {
    final src = node.attrs['src'] as String? ?? '';
    final mode = node.attrs['mode'] as String? ?? 'live';
    final style = node.attrs['style'] as Map<String, dynamic>? ?? {};
    
    return Container(
      key: node.key != null ? Key(node.key!) : null,
      width: _parseDouble(style['width']),
      height: _parseDouble(style['height']),
      color: Colors.black,
      child: Center(
        child: Icon(
          Icons.live_tv,
          color: Colors.white,
          size: 48,
        ),
      ),
    );
  }
}

/// Canvas 组件映射器
class CanvasComponentMapper extends BaseComponentMapper {
  @override
  String get wxmlTag => 'canvas';
  
  @override
  Type get widgetType => CustomPaint;
  
  @override
  Widget buildWidget(VNode node, BuildContext context, {
    Map<String, dynamic>? pageData,
    Function(String handlerName, Map<String, dynamic>? event)? onEvent,
  }) {
    final style = node.attrs['style'] as Map<String, dynamic>? ?? {};
    final canvasId = node.attrs['canvas-id'] as String? ?? node.attrs['id'] as String? ?? '';
    
    return Container(
      key: node.key != null ? Key(node.key!) : null,
      width: _parseDouble(style['width']) > 0 ? _parseDouble(style['width']) : 300,
      height: _parseDouble(style['height']) > 0 ? _parseDouble(style['height']) : 225,
      color: Colors.white,
      child: CustomPaint(
        painter: _CanvasPainter(canvasId),
      ),
    );
  }
}

class _CanvasPainter extends CustomPainter {
  final String canvasId;
  
  _CanvasPainter(this.canvasId);
  
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.grey[300]!
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    
    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.width, size.height),
      paint,
    );
  }
  
  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Map 组件映射器
class MapComponentMapper extends BaseComponentMapper {
  @override
  String get wxmlTag => 'map';
  
  @override
  Type get widgetType => Container;
  
  @override
  Widget buildWidget(VNode node, BuildContext context, {
    Map<String, dynamic>? pageData,
    Function(String handlerName, Map<String, dynamic>? event)? onEvent,
  }) {
    final style = node.attrs['style'] as Map<String, dynamic>? ?? {};
    final latitude = node.attrs['latitude'] as String?;
    final longitude = node.attrs['longitude'] as String?;
    final scale = int.tryParse(node.attrs['scale'] as String? ?? '16') ?? 16;
    final markers = node.attrs['markers'];
    final covers = node.attrs['covers'];
    
    return Container(
      key: node.key != null ? Key(node.key!) : null,
      width: _parseDouble(style['width']) > 0 ? _parseDouble(style['width']) : 300,
      height: _parseDouble(style['height']) > 0 ? _parseDouble(style['height']) : 300,
      decoration: BoxDecoration(
        color: Colors.green[100],
        border: Border.all(color: Colors.green),
      ),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.map, size: 48, color: Colors.green),
            if (latitude != null && longitude != null)
              Text('$latitude, $longitude'),
            Text('Scale: $scale'),
          ],
        ),
      ),
    );
  }
}

/// WebView 组件映射器
class WebViewComponentMapper extends BaseComponentMapper {
  @override
  String get wxmlTag => 'web-view';
  
  @override
  Type get widgetType => Container;
  
  @override
  Widget buildWidget(VNode node, BuildContext context, {
    Map<String, dynamic>? pageData,
    Function(String handlerName, Map<String, dynamic>? event)? onEvent,
  }) {
    final src = node.attrs['src'] as String? ?? '';
    
    return Container(
      key: node.key != null ? Key(node.key!) : null,
      color: Colors.white,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.web, size: 48, color: Colors.blue),
            Text('WebView: $src'),
          ],
        ),
      ),
    );
  }
}

/// OpenData 组件映射器
class OpenDataComponentMapper extends BaseComponentMapper {
  @override
  String get wxmlTag => 'open-data';
  
  @override
  Type get widgetType => Container;
  
  @override
  Widget buildWidget(VNode node, BuildContext context, {
    Map<String, dynamic>? pageData,
    Function(String handlerName, Map<String, dynamic>? event)? onEvent,
  }) {
    final type = node.attrs['type'] as String? ?? 'userNickName';
    final openGId = node.attrs['open-g-id'] as String?;
    
    return Container(
      key: node.key != null ? Key(node.key!) : null,
      padding: const EdgeInsets.all(8),
      child: Text(
        'OpenData [$type]',
        style: const TextStyle(fontSize: 14),
      ),
    );
  }
}

/// Slot 组件映射器
class SlotComponentMapper extends BaseComponentMapper {
  @override
  String get wxmlTag => 'slot';
  
  @override
  Type get widgetType => SizedBox;
  
  @override
  Widget buildWidget(VNode node, BuildContext context, {
    Map<String, dynamic>? pageData,
    Function(String handlerName, Map<String, dynamic>? event)? onEvent,
  }) {
    final name = node.attrs['name'] as String?;
    
    return SizedBox(
      key: node.key != null ? Key(node.key!) : null,
      name: name,
    );
  }
}
