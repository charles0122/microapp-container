/// MicroApp Runtime for Flutter
/// 
/// 小程序运行时引擎，提供 WXML 渲染、JS 执行和完整的小程序支持
library microapp_runtime;

// ============ 运行时核心 ============
export 'src/runtime/microapp_runtime.dart';

// ============ 渲染引擎 ============
export 'src/rendering/wxml_parser.dart';
export 'src/rendering/virtual_dom.dart';
export 'src/rendering/component_mapper.dart';
export 'src/rendering/style_parser.dart';
export 'src/rendering/data_binding.dart';
export 'src/rendering/event_dispatcher.dart';

// ============ JS 引擎 ============
export 'src/js_engine/js_engine.dart';
export 'src/js_engine/quickjs_engine.dart';

// ============ API ============
export 'src/api/storage_api.dart';
export 'src/api/ui_api.dart';
export 'src/api/navigation_api.dart';
export 'src/api/network_api.dart';
export 'src/api/system_api.dart';

// ============ 运行时 ============
export 'src/runtime/app_context.dart';
export 'src/runtime/page_context.dart';
export 'src/runtime/component_context.dart';
