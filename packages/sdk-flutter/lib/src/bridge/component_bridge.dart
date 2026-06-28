/// 组件桥接层 - 小程序组件到Flutter组件的映射

import 'package:flutter/material.dart';
import '../utils/logger.dart';

class ComponentDefinition {
  final String name;
  final Map<String, String> attributes;
  final List<String> events;
  final Widget Function(Map<String, dynamic>, List<Widget>) builder;

  ComponentDefinition({
    required this.name,
    required this.attributes,
    required this.events,
    required this.builder,
  });
}

class ComponentBridge {
  final Logger _logger = Logger();
  final Map<String, ComponentDefinition> _componentRegistry = {};

  ComponentBridge() {
    _initializeStandardComponents();
  }

  void registerComponent(ComponentDefinition definition) {
    _logger.debug('Registering component: ${definition.name}');
    _componentRegistry[definition.name] = definition;
  }

  ComponentDefinition? getComponent(String name) {
    return _componentRegistry[name];
  }

  List<String> getAllComponents() {
    return _componentRegistry.keys.toList();
  }

  Widget buildComponent(String componentName, Map<String, dynamic> props, List<Widget> children) {
    final definition = _componentRegistry[componentName];
    if (definition == null) {
      _logger.warn('Unknown component: $componentName');
      return Container(child: Text('Unknown component: $componentName'));
    }
    return definition.builder(props, children);
  }

  void _initializeStandardComponents() {
    _logger.info('Initializing standard components');

    // View component
    registerComponent(ComponentDefinition(
      name: 'view',
      attributes: {'class': 'className', 'style': 'style', 'hidden': 'hidden'},
      events: ['tap', 'touchstart', 'touchmove', 'touchend', 'longpress'],
      builder: (props, children) {
        return Container(
          child: Column(children: children),
        );
      },
    ));

    // Text component
    registerComponent(ComponentDefinition(
      name: 'text',
      attributes: {'class': 'className', 'style': 'style', 'selectable': 'selectable'},
      events: ['tap'],
      builder: (props, children) {
        return Text(props['text']?.toString() ?? '');
      },
    ));

    // Image component
    registerComponent(ComponentDefinition(
      name: 'image',
      attributes: {
        'src': 'src',
        'mode': 'mode',
        'class': 'className',
        'style': 'style',
        'lazy-load': 'lazyLoad',
      },
      events: ['tap', 'error', 'load'],
      builder: (props, children) {
        final src = props['src']?.toString() ?? '';
        return Image.network(src, errorBuilder: (ctx, err, _) => Icon(Icons.broken_image));
      },
    ));

    // Button component
    registerComponent(ComponentDefinition(
      name: 'button',
      attributes: {
        'size': 'size',
        'type': 'type',
        'plain': 'plain',
        'disabled': 'disabled',
        'loading': 'loading',
        'class': 'className',
        'style': 'style',
      },
      events: ['tap'],
      builder: (props, children) {
        final isDisabled = props['disabled'] == true;
        return ElevatedButton(
          onPressed: isDisabled ? null : () {},
          child: Text(props['text']?.toString() ?? ''),
        );
      },
    ));

    // Input component
    registerComponent(ComponentDefinition(
      name: 'input',
      attributes: {
        'value': 'value',
        'type': 'type',
        'password': 'password',
        'placeholder': 'placeholder',
        'disabled': 'disabled',
        'maxlength': 'maxLength',
        'class': 'className',
        'style': 'style',
      },
      events: ['focus', 'blur', 'input', 'confirm'],
      builder: (props, children) {
        return TextField(
          controller: TextEditingController(text: props['value']?.toString()),
          decoration: InputDecoration(
            hintText: props['placeholder']?.toString(),
          ),
          enabled: props['disabled'] != true,
        );
      },
    ));

    // ScrollView component
    registerComponent(ComponentDefinition(
      name: 'scroll-view',
      attributes: {
        'scroll-x': 'scrollX',
        'scroll-y': 'scrollY',
        'scroll-top': 'scrollTop',
        'scroll-left': 'scrollLeft',
        'class': 'className',
        'style': 'style',
      },
      events: ['scrolltoupper', 'scrolltolower', 'scroll'],
      builder: (props, children) {
        return SingleChildScrollView(
          scrollDirection: props['scrollX'] == true ? Axis.horizontal : Axis.vertical,
          child: Column(children: children),
        );
      },
    ));

    // Icon component
    registerComponent(ComponentDefinition(
      name: 'icon',
      attributes: {'type': 'type', 'size': 'size', 'color': 'color'},
      events: ['tap'],
      builder: (props, children) {
        return Icon(
          Icons.star,
          size: double.tryParse(props['size']?.toString() ?? '24') ?? 24,
        );
      },
    ));

    // Checkbox component
    registerComponent(ComponentDefinition(
      name: 'checkbox',
      attributes: {'checked': 'checked', 'disabled': 'disabled'},
      events: ['change'],
      builder: (props, children) {
        return Checkbox(
          value: props['checked'] == true,
          onChanged: props['disabled'] == true ? null : (_) {},
        );
      },
    ));

    // Switch component
    registerComponent(ComponentDefinition(
      name: 'switch',
      attributes: {'checked': 'checked', 'disabled': 'disabled', 'color': 'color'},
      events: ['change'],
      builder: (props, children) {
        return Switch(
          value: props['checked'] == true,
          onChanged: props['disabled'] == true ? null : (_) {},
        );
      },
    ));

    _logger.info('Standard components initialized');
  }
}
