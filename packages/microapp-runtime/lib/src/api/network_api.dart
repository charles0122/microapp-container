import 'dart:convert';
import 'dart:io';

/// 网络请求配置
class NetworkConfig {
  final String baseURL;
  final int timeout;
  final Map<String, String> headers;
  final String? certificate;
  
  const NetworkConfig({
    this.baseURL = '',
    this.timeout = 30000,
    this.headers = const {},
    this.certificate,
  });
}

/// 网络 API
/// 提供小程序网络请求功能
class NetworkAPI {
  final Map<String, String> _requestHeaders = {};
  final NetworkConfig _config;
  
  NetworkAPI({NetworkConfig? config}) : _config = config ?? const NetworkConfig();
  
  /// 发起请求
  Future<Map<String, dynamic>?> request({
    required String url,
    String method = 'GET',
    Map<String, dynamic>? data,
    Map<String, String>? headers,
    int timeout = 30000,
  }) async {
    try {
      final uri = Uri.parse(_config.baseURL.isNotEmpty ? '${_config.baseURL}$url' : url);
      final httpHeaders = <String, String>{
        'Content-Type': 'application/json',
        ..._config.headers,
        ...?_requestHeaders,
        ...?headers,
      };
      
      HttpClient client = HttpClient();
      client.connectionTimeout = Duration(milliseconds: timeout);
      
      HttpClientRequest request;
      if (method == 'GET') {
        request = await client.getUrl(uri);
      } else if (method == 'POST') {
        request = await client.postUrl(uri);
      } else if (method == 'PUT') {
        request = await client.putUrl(uri);
      } else if (method == 'DELETE') {
        request = await client.deleteUrl(uri);
      } else {
        return null;
      }
      
      httpHeaders.forEach((key, value) {
        request.headers.set(key, value);
      });
      
      if (data != null && method != 'GET') {
        request.write(jsonEncode(data));
      }
      
      final response = await request.close();
      final responseBody = await response.transform(utf8.decoder).join();
      
      client.close();
      
      return {
        'statusCode': response.statusCode,
        'data': jsonDecode(responseBody),
        'headers': response.headers,
      };
    } catch (e) {
      return {
        'statusCode': -1,
        'error': e.toString(),
      };
    }
  }
  
  /// 发送 GET 请求
  Future<Map<String, dynamic>?> get({
    required String url,
    Map<String, dynamic>? data,
    Map<String, String>? headers,
  }) {
    var requestUrl = url;
    if (data != null && data.isNotEmpty) {
      final queryString = data.entries
          .map((e) => '${e.key}=${Uri.encodeComponent(e.value.toString())}')
          .join('&');
      requestUrl = '$url?$queryString';
    }
    
    return request(
      url: requestUrl,
      method: 'GET',
      headers: headers,
    );
  }
  
  /// 发送 POST 请求
  Future<Map<String, dynamic>?> post({
    required String url,
    Map<String, dynamic>? data,
    Map<String, String>? headers,
  }) {
    return request(
      url: url,
      method: 'POST',
      data: data,
      headers: headers,
    );
  }
  
  /// 发送 PUT 请求
  Future<Map<String, dynamic>?> put({
    required String url,
    Map<String, dynamic>? data,
    Map<String, String>? headers,
  }) {
    return request(
      url: url,
      method: 'PUT',
      data: data,
      headers: headers,
    );
  }
  
  /// 发送 DELETE 请求
  Future<Map<String, dynamic>?> delete({
    required String url,
    Map<String, dynamic>? data,
    Map<String, String>? headers,
  }) {
    return request(
      url: url,
      method: 'DELETE',
      data: data,
      headers: headers,
    );
  }
  
  /// 上传文件
  Future<Map<String, dynamic>?> uploadFile({
    required String url,
    required String filePath,
    String name = 'file',
    Map<String, String>? formData,
    Map<String, String>? headers,
  }) async {
    // 实现文件上传
    return null;
  }
  
  /// 下载文件
  Future<String?> downloadFile({
    required String url,
    String? filePath,
    Map<String, String>? headers,
  }) async {
    // 实现文件下载
    return null;
  }
  
  /// 设置请求头
  void setRequestHeader(String key, String value) {
    _requestHeaders[key] = value;
  }
  
  /// 移除请求头
  void removeRequestHeader(String key) {
    _requestHeaders.remove(key);
  }
  
  /// 获取请求头
  Map<String, String> getRequestHeaders() {
    return Map.unmodifiable(_requestHeaders);
  }
  
  /// 取消请求
  void abortRequest(String requestId) {
    // 取消指定请求
  }
  
  /// 取消所有请求
  void abortAllRequests() {
    // 取消所有请求
  }
}

/// WebSocket 连接状态
enum WebSocketState {
  connecting,
  open,
  closing,
  closed,
}

/// WebSocket 消息类型
enum WebSocketMessageType {
  text,
  binary,
}

/// WebSocket 连接
class WebSocketConnection {
  final String url;
  final List<String> protocols;
  WebSocketState _state = WebSocketState.closed;
  void Function(String message)? onMessage;
  void Function()? onOpen;
  void Function(String error)? onError;
  void Function(int code, String reason)? onClose;
  
  WebSocketConnection({
    required this.url,
    this.protocols = const [],
  });
  
  WebSocketState get state => _state;
  
  /// 连接 WebSocket
  Future<void> connect() async {
    _state = WebSocketState.connecting;
    // 实现 WebSocket 连接
  }
  
  /// 发送消息
  Future<void> send(dynamic data) async {
    if (_state != WebSocketState.open) {
      throw Exception('WebSocket is not open');
    }
  }
  
  /// 关闭连接
  Future<void> close(int code, String reason) async {
    _state = WebSocketState.closing;
    // 关闭连接
    _state = WebSocketState.closed;
  }
}
