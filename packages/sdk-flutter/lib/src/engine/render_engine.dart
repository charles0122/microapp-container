/// 渲染引擎 - 小程序UI渲染

import 'package:flutter/material.dart';
import '../bridge/component_bridge.dart';
import '../utils/logger.dart';

class RenderContext {
  final String id;
  final ComponentBridge componentBridge;
  final Map<String, Widget> _views = {};
  final Map<String, Map<String, dynamic>> _viewStates = {};
  final Map<String, Map<String, dynamic>> _viewStyles = {};

  RenderContext(this.id) : componentBridge = ComponentBridge();

  Widget createView(String componentType, Map<String, dynamic> props, List<Widget> children) {
    final viewId = props['id']?.toString() ?? 'view_${DateTime.now().millisecondsSinceEpoch}';
    _viewStates[viewId] = props;
    final widget = componentBridge.buildComponent(componentType, props, children);
    _views[viewId] = widget;
    return widget;
  }

  void updateView(String viewId, Map<String, dynamic> props) {
    _viewStates[viewId] = {...?_viewStates[viewId], ...props};
  }

  void destroyView(String viewId) {
    _views.remove(viewId);
    _viewStates.remove(viewId);
    _viewStyles.remove(viewId);
  }

  void setStyles(String viewId, Map<String, dynamic> styles) {
    _viewStyles[viewId] = styles;
  }

  Widget? getView(String viewId) {
    return _views[viewId];
  }

  void dispose() {
    _views.clear();
    _viewStates.clear();
    _viewStyles.clear();
  }
}

class RenderEngine {
  final Logger _logger = Logger();
  final Map<String, RenderContext> _contexts = {};

  Future<void> init() async {
    _logger.info('Initializing render engine');
  }

  Future<RenderContext> createContext(String appletId) async {
    _logger.debug('Creating render context for applet: $appletId');
    final context = RenderContext(appletId);
    _contexts[appletId] = context;
    return context;
  }

  Future<void> destroyContext(String appletId) async {
    _logger.debug('Destroying render context for applet: $appletId');
    final context = _contexts[appletId];
    if (context != null) {
      context.dispose();
      _contexts.remove(appletId);
    }
  }

  Future<void> destroy() async {
    _logger.info('Destroying render engine');
    for (final context in _contexts.values) {
      context.dispose();
    }
    _contexts.clear();
  }

  List<String> getActiveContexts() {
    return _contexts.keys.toList();
  }
}
