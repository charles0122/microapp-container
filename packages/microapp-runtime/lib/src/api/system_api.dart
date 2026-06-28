import 'dart:io';

/// 系统 API
/// 提供小程序系统相关功能
class SystemAPI {
  /// 获取系统信息
  Future<Map<String, dynamic>> getSystemInfo() async {
    return {
      'brand': Platform.operatingSystem,
      'model': Platform.operatingSystem,
      'platform': Platform.operatingSystem,
      'system': '${Platform.operatingSystem} ${Platform.operatingSystemVersion}',
      'version': '1.0.0',
      'screenWidth': 375.0,
      'screenHeight': 812.0,
      'windowWidth': 375.0,
      'windowHeight': 812.0,
      'pixelRatio': 2.0,
      'language': Platform.localeName,
      'fontSizeSetting': 16.0,
      'batteryLevel': 100,
      'wifiEnabled': true,
      'locationEnabled': false,
      'bluetoothEnabled': false,
    };
  }
  
  /// 获取设备信息
  Future<Map<String, dynamic>> getDeviceInfo() async {
    return {
      'brand': Platform.operatingSystem,
      'model': Platform.operatingSystem,
      'platform': Platform.operatingSystem,
    };
  }
  
  /// 获取网络状态
  Future<Map<String, dynamic>> getNetworkType() async {
    return {
      'networkType': 'wifi',
      'isConnected': true,
    };
  }
  
  /// 监听网络状态变化
  void onNetworkStatusChange(void Function(Map<String, dynamic> result) callback) {
    // 监听网络状态变化
  }
  
  /// 获取电池电量
  Future<int> getBatteryInfo() async {
    return 100;
  }
  
  /// 获取剪贴板内容
  Future<String?> getClipboardData() async {
    // 获取剪贴板内容
    return null;
  }
  
  /// 设置剪贴板内容
  Future<void> setClipboardData(String data) async {
    // 设置剪贴板内容
  }
  
  /// 获取位置
  Future<Map<String, dynamic>?> getLocation({
    String type = 'gcj02',
    int accuracy = 'high',
  }) async {
    return {
      'latitude': 39.9042,
      'longitude': 116.4074,
      'altitude': 0,
      'accuracy': 65,
      'verticalAccuracy': 65,
      'horizontalAccuracy': 65,
      'speed': -1,
      'country': '中国',
      'province': '北京市',
      'city': '北京市',
      'cityCode': '010',
      'district': '朝阳区',
      'street': '某某街道',
    };
  }
  
  /// 打开设置页面
  Future<bool> openSetting() async {
    return true;
  }
  
  /// 获取设置
  Future<Map<String, bool>> getSetting() async {
    return {
      'scope.userLocation': false,
      'scope.address': false,
      'scope.record': false,
      'scope.camera': false,
    };
  }
  
  /// 授权设置
  Future<bool> authorize({
    required String scope,
  }) async {
    return true;
  }
  
  /// 验证权限
  Future<Map<String, dynamic>> checkIsSupportSoterAuthentication() async {
    return {
      'supportMode': ['fingerPrint', 'facial'],
      'errMsg': 'checkIsSupportSoterAuthentication:ok',
    };
  }
  
  /// 振动
  Future<void> vibrate({int duration = 300}) async {
    // 振动
  }
  
  /// 拨打电话
  Future<void> makePhoneCall(String phoneNumber) async {
    // 拨打电话
  }
  
  /// 发送邮件
  Future<void> sendEmail(String title, String body) async {
    // 发送邮件
  }
  
  /// 设置屏幕亮度
  Future<void> setScreenBrightness({
    required double value,
    bool keepScreenOn = false,
  }) async {
    // 设置屏幕亮度
  }
  
  /// 获取屏幕亮度
  Future<double> getScreenBrightness() async {
    return 0.5;
  }
  
  /// 设置屏幕常亮
  Future<void> setKeepScreenOn(bool keepScreenOn) async {
    // 设置屏幕常亮
  }
  
  /// 添加手机联系人
  Future<void> addPhoneContact(Map<String, dynamic> contact) async {
    // 添加手机联系人
  }
  
  /// 截图
  Future<String?> captureScreen() async {
    // 截图
    return null;
  }
  
  /// 获取 WiFi 列表
  Future<List<Map<String, dynamic>>> getWifiList() async {
    return [];
  }
  
  /// 获取应用信息
  Future<Map<String, dynamic>> getAppBaseInfo() async {
    return {
      'appId': 'wx0000000000000000',
      'appName': 'MicroApp',
      'appVersion': '1.0.0',
      'appBuild': '1',
      'appScheme': 'microapp',
    };
  }
  
  /// 获取更新信息
  Future<Map<String, dynamic>> getUpdateInfo() async {
    return {
      'updateType': 'none',
    };
  }
}

/// 权限定义
class Permission {
  static const String userLocation = 'scope.userLocation';
  static const String userLocationWhenInUse = 'scope.userLocationWhenInUse';
  static const String userLocationAlways = 'scope.userLocationAlways';
  static const String address = 'scope.address';
  static const String record = 'scope.record';
  static const String camera = 'scope.camera';
  static const String photoLibrary = 'scope.photoLibrary';
  static const String savePhotoToAlbum = 'scope.savePhotoToAlbum';
  static const String bluetooth = 'scope.bluetooth';
  static const String invoice = 'scope.invoice';
  static const String invoiceTitle = 'scope.invoiceTitle';
  static const String werun = 'scope.werun';
}
