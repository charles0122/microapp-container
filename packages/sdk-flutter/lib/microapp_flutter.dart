/// MicroApp Container SDK for Flutter
///
/// 让 Flutter 应用能够集成小程序运行能力，成为超级应用平台。
///
/// 示例：
/// ```dart
/// import 'package:microapp_flutter/microapp_flutter.dart';
///
/// await MicroAppSDK.init(appId: 'your_app_id', serverUrl: 'https://your-server.com');
/// await MicroAppSDK.launchApplet(appletId: 'todo_applet');
/// ```

library microapp_flutter;

// Core
export 'src/core/microapp_sdk.dart';
export 'src/core/runtime.dart';
export 'src/core/config.dart';

// Engine
export 'src/engine/js_engine.dart';
export 'src/engine/render_engine.dart';

// Bridge
export 'src/bridge/api_bridge.dart';
export 'src/bridge/component_bridge.dart';
export 'src/bridge/event_bridge.dart';

// Managers
export 'src/manager/applet_manager.dart';
export 'src/manager/package_manager.dart';
export 'src/manager/storage_manager.dart';

// Models
export 'src/models/applet.dart';
export 'src/models/version.dart';

// Widgets
export 'src/widgets/applet_container.dart';
export 'src/widgets/applet_store.dart';

// Utils
export 'src/utils/logger.dart';
export 'src/utils/performance.dart';
