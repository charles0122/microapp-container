import Foundation

/// 网络 API
public class NetworkAPI: RuntimeAPI {
    
    private weak var runtime: MicroAppRuntime?
    
    public init() {}
    
    public func register(in runtime: MicroAppRuntime) {
        self.runtime = runtime
    }
    
    /// 发送请求
    public func request(_ options: [String: Any], completion: @escaping (Result<[String: Any], Error>) -> Void) {
        guard let url = options["url"] as? String else {
            completion(.failure(NetworkError.invalidURL))
            return
        }
        
        let method = (options["method"] as? String)?.uppercased() ?? "GET"
        let header = options["header"] as? [String: String] ?? [:]
        let data = options["data"] as? [String: Any]
        let timeout = options["timeout"] as? Double ?? 30000
        
        // 构建请求
        guard let requestURL = URL(string: url) else {
            completion(.failure(NetworkError.invalidURL))
            return
        }
        
        var request = URLRequest(url: requestURL)
        request.httpMethod = method
        request.timeoutInterval = timeout / 1000
        
        // 设置请求头
        for (key, value) in header {
            request.setValue(value, forHTTPHeaderField: key)
        }
        
        // 设置默认请求头
        if header["Content-Type"] == nil {
            request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        }
        
        // 设置请求体
        if let data = data {
            request.httpBody = try? JSONSerialization.data(withJSONObject: data)
        }
        
        // 发送请求
        let task = URLSession.shared.dataTask(with: request) { data, response, error in
            DispatchQueue.main.async {
                if let error = error {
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
                
                var result: [String: Any] = [
                    "statusCode": httpResponse.statusCode,
                    "header": httpResponse.allHeaderFields as? [String: String] ?? [:],
                    "data": data
                ]
                
                // 尝试解析 JSON
                if let json = try? JSONSerialization.jsonObject(with: data) {
                    result["data"] = json
                }
                
                completion(.success(result))
            }
        }
        
        task.resume()
    }
    
    /// 下载文件
    public func downloadFile(_ options: [String: Any], completion: @escaping (Result<[String: Any], Error>) -> Void) {
        guard let urlString = options["url"] as? String,
              let url = URL(string: urlString) else {
            completion(.failure(NetworkError.invalidURL))
            return
        }
        
        let destination = options["filePath"] as? String
        
        let task = URLSession.shared.downloadTask(with: url) { tempURL, response, error in
            DispatchQueue.main.async {
                if let error = error {
                    completion(.failure(error))
                    return
                }
                
                guard let tempURL = tempURL else {
                    completion(.failure(NetworkError.noData))
                    return
                }
                
                var result: [String: Any] = [
                    "tempFilePath": tempURL.path
                ]
                
                // 如果指定了目标路径，移动文件
                if let destination = destination {
                    let destURL = URL(fileURLWithPath: destination)
                    do {
                        if FileManager.default.fileExists(atPath: destination) {
                            try FileManager.default.removeItem(at: destURL)
                        }
                        try FileManager.default.moveItem(at: tempURL, to: destURL)
                        result["filePath"] = destination
                    } catch {
                        completion(.failure(error))
                        return
                    }
                }
                
                completion(.success(result))
            }
        }
        
        task.resume()
    }
    
    /// 上传文件
    public func uploadFile(_ options: [String: Any], completion: @escaping (Result<[String: Any], Error>) -> Void) {
        guard let urlString = options["url"] as? String,
              let url = URL(string: urlString) else {
            completion(.failure(NetworkError.invalidURL))
            return
        }
        
        let filePath = options["filePath"] as? String
        let name = options["name"] as? String ?? "file"
        let header = options["header"] as? [String: String] ?? [:]
        
        guard let fileURL = filePath.flatMap({ URL(fileURLWithPath: $0) }),
              FileManager.default.fileExists(atPath: filePath ?? "") else {
            completion(.failure(NetworkError.fileNotFound))
            return
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        
        for (key, value) in header {
            request.setValue(value, forHTTPHeaderField: key)
        }
        
        let boundary = "Boundary-\(UUID().uuidString)"
        request.setValue("multipart/form-data; boundary=\(boundary)", forHTTPHeaderField: "Content-Type")
        
        // 构建 multipart 请求体
        var body = Data()
        if let fileData = try? Data(contentsOf: fileURL) {
            body.append("--\(boundary)\r\n".data(using: .utf8)!)
            body.append("Content-Disposition: form-data; name=\"\(name)\"; filename=\"\(fileURL.lastPathComponent)\"\r\n".data(using: .utf8)!)
            body.append("Content-Type: application/octet-stream\r\n\r\n".data(using: .utf8)!)
            body.append(fileData)
            body.append("\r\n".data(using: .utf8)!)
        }
        body.append("--\(boundary)--\r\n".data(using: .utf8)!)
        
        request.httpBody = body
        
        let task = URLSession.shared.dataTask(with: request) { data, response, error in
            DispatchQueue.main.async {
                if let error = error {
                    completion(.failure(error))
                    return
                }
                
                guard let httpResponse = response as? HTTPURLResponse,
                      let data = data else {
                    completion(.failure(NetworkError.invalidResponse))
                    return
                }
                
                var result: [String: Any] = [
                    "statusCode": httpResponse.statusCode,
                    "data": data
                ]
                
                if let json = try? JSONSerialization.jsonObject(with: data) {
                    result["data"] = json
                }
                
                completion(.success(result))
            }
        }
        
        task.resume()
    }
}

/// 网络错误
public enum NetworkError: Error {
    case invalidURL
    case invalidResponse
    case noData
    case fileNotFound
    case timeout
}

/// 网络管理器
public class NetworkManager {
    public static let shared = NetworkManager()
    
    private let session: URLSession
    
    private init() {
        let config = URLSessionConfiguration.default
        config.timeoutIntervalForRequest = 30
        config.timeoutIntervalForResource = 60
        session = URLSession(configuration: config)
    }
    
    /// 设置请求头
    public func setHeader(_ headers: [String: String]) {
        // 全局请求头设置
    }
}
