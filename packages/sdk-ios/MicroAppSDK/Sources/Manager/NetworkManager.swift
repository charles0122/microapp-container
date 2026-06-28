import Foundation
import Network

/// 网络管理器
final class NetworkManager {
    
    /// 单例
    static let shared = NetworkManager()
    
    /// 当前网络类型
    private(set) var currentNetworkType: NetworkType = .unknown
    
    /// 网络监控器
    private let monitor: NWPathMonitor
    private let monitorQueue = DispatchQueue(label: "com.microapp.networkmonitor")
    
    private init() {
        monitor = NWPathMonitor()
        startMonitoring()
    }
    
    /// 开始监控网络状态
    private func startMonitoring() {
        monitor.pathUpdateHandler = { [weak self] path in
            if path.usesInterfaceType(.wifi) {
                self?.currentNetworkType = .wifi
            } else if path.usesInterfaceType(.cellular) {
                self?.currentNetworkType = .cellular
            } else if path.status == .satisfied {
                self?.currentNetworkType = .unknown
            } else {
                self?.currentNetworkType = .none
            }
            
            Logger.log("Network status changed: \(self?.currentNetworkType.rawValue ?? "unknown")", level: .debug)
        }
        
        monitor.start(queue: monitorQueue)
    }
    
    /// 获取当前网络类型
    func getCurrentNetworkType() -> NetworkType {
        return currentNetworkType
    }
    
    /// 发送网络请求
    func request(_ config: RequestConfig, completion: @escaping (Result<ResponseData, Error>) -> Void) {
        guard let url = URL(string: config.url) else {
            completion(.failure(NetworkError.invalidURL))
            return
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = config.method
        request.timeoutInterval = config.timeout
        
        // 设置请求头
        if let header = config.header {
            for (key, value) in header {
                request.setValue(value, forHTTPHeaderField: key)
            }
        }
        
        // 设置请求体
        if let data = config.data {
            request.httpBody = data
            if request.value(forHTTPHeaderField: "Content-Type") == nil {
                request.setValue("application/json", forHTTPHeaderField: "Content-Type")
            }
        }
        
        // 添加认证信息
        if let appId = MicroAppSDK.shared.config.appId.isEmpty ? nil : MicroAppSDK.shared.config.appId,
           let appSecret = MicroAppSDK.shared.config.appSecret.isEmpty ? nil : MicroAppSDK.shared.config.appSecret {
            let authString = "\(appId):\(appSecret)"
            if let authData = authString.data(using: .utf8) {
                let base64Auth = authData.base64EncodedString()
                request.setValue("Basic \(base64Auth)", forHTTPHeaderField: "Authorization")
            }
        }
        
        URLSession.shared.dataTask(with: request) { data, response, error in
            if let error = error {
                Logger.log("Network request failed: \(error.localizedDescription)", level: .error)
                completion(.failure(error))
                return
            }
            
            guard let httpResponse = response as? HTTPURLResponse else {
                completion(.failure(NetworkError.invalidResponse))
                return
            }
            
            guard let data = data else {
                completion(.failure(NetworkError.noData))
                return
            }
            
            var header: [String: String] = [:]
            for (key, value) in httpResponse.allHeaderFields {
                if let keyString = key as? String,
                   let valueString = value as? String {
                    header[keyString] = valueString
                }
            }
            
            let responseData = ResponseData(
                data: data,
                statusCode: httpResponse.statusCode,
                header: header
            )
            
            completion(.success(responseData))
        }.resume()
    }
    
    /// 下载文件
    func downloadFile(url: String, completion: @escaping (Result<String, Error>) -> Void) {
        guard let fileURL = URL(string: url) else {
            completion(.failure(NetworkError.invalidURL))
            return
        }
        
        let task = URLSession.shared.downloadTask(with: fileURL) { tempURL, response, error in
            if let error = error {
                Logger.log("File download failed: \(error.localizedDescription)", level: .error)
                completion(.failure(error))
                return
            }
            
            guard let tempURL = tempURL else {
                completion(.failure(NetworkError.noData))
                return
            }
            
            // 移动到缓存目录
            let cacheDir = FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask).first!
            let destinationURL = cacheDir.appendingPathComponent(UUID().uuidString + ".tmp")
            
            do {
                try FileManager.default.moveItem(at: tempURL, to: destinationURL)
                completion(.success(destinationURL.path))
            } catch {
                completion(.failure(error))
            }
        }
        
        task.resume()
    }
    
    deinit {
        monitor.cancel()
    }
}

// MARK: - Network Extension for NetworkType

import Foundation

extension NetworkType {
    init(wifi: Bool, cellular: Bool) {
        if wifi {
            self = .wifi
        } else if cellular {
            self = .cellular
        } else {
            self = .none
        }
    }
}

// MARK: - NetworkError

enum NetworkError: LocalizedError {
    case invalidURL
    case invalidResponse
    case noData
    case timeout
    case unauthorized
    case serverError(Int)
    
    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "无效的 URL"
        case .invalidResponse:
            return "无效的响应"
        case .noData:
            return "没有数据"
        case .timeout:
            return "请求超时"
        case .unauthorized:
            return "未授权"
        case .serverError(let code):
            return "服务器错误: \(code)"
        }
    }
}
