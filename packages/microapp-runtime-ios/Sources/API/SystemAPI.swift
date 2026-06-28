import UIKit

/// 系统 API
public class SystemAPI: RuntimeAPI {
    
    private weak var runtime: MicroAppRuntime?
    
    public init() {}
    
    public func register(in runtime: MicroAppRuntime) {
        self.runtime = runtime
    }
    
    /// 获取系统信息
    public func getSystemInfo(_ completion: @escaping (Result<[String: Any], Error>) -> Void) {
        let info = getSystemInfoSync()
        completion(.success(info))
    }
    
    /// 同步获取系统信息
    public func getSystemInfoSync() -> [String: Any] {
        let device = UIDevice.current
        let screen = UIScreen.main
        
        return [
            "brand": "iOS",
            "model": device.model,
            "system": device.systemVersion,
            "platform": "ios",
            "version": device.systemVersion,
            "SDKVersion": "2.0.0",
            "pixelRatio": screen.scale,
            "screenWidth": screen.bounds.width * screen.scale,
            "screenHeight": screen.bounds.height * screen.scale,
            "windowWidth": screen.bounds.width,
            "windowHeight": screen.bounds.height,
            "statusBarHeight": getStatusBarHeight(),
            "navigationBarHeight": getNavigationBarHeight(),
            "tabBarHeight": getTabBarHeight(),
            "language": Locale.preferredLanguages.first ?? "zh_CN",
            "locale": Locale.current.identifier,
            "theme": traitCollection.userInterfaceStyle == .dark ? "dark" : "light"
        ]
    }
    
    private func getStatusBarHeight() -> CGFloat {
        return UIApplication.shared.connectedScenes
            .compactMap({ $0 as? UIWindowScene })
            .flatMap({ $0.windows })
            .first(where: { $0.isKeyWindow })?
            .windowScene?
            .statusBarManager?
            .statusBarHeight ?? 20
    }
    
    private func getNavigationBarHeight() -> CGFloat {
        return 44
    }
    
    private func getTabBarHeight() -> CGFloat {
        return 49
    }
    
    /// 获取设备信息
    public func getDeviceInfo() -> [String: Any] {
        let device = UIDevice.current
        
        return [
            "brand": "Apple",
            "model": device.model,
            "platform": "iOS",
            "system": device.systemVersion
        ]
    }
    
    /// 获取位置
    public func getLocation(_ options: [String: Any], completion: @escaping (Result<[String: Any], Error>) -> Void) {
        // 简化实现，实际应使用 CoreLocation
        completion(.success([
            "latitude": 0.0,
            "longitude": 0.0,
            "speed": 0.0,
            "accuracy": 0.0,
            "altitude": 0.0,
            "verticalAccuracy": 0.0,
            "horizontalAccuracy": 0.0
        ]))
    }
    
    /// 选择图片
    public func chooseImage(_ options: [String: Any], completion: @escaping (Result<[String: Any], Error>) -> Void) {
        let count = options["count"] as? Int ?? 1
        let sourceType = options["sourceType"] as? [String] ?? ["album", "camera"]
        let sizeType = options["sizeType"] as? [String] ?? ["original"]
        
        DispatchQueue.main.async {
            let picker = UIImagePickerController()
            
            if sourceType.contains("camera") && sourceType.contains("album") {
                // 让用户选择
            } else if sourceType.contains("camera") {
                picker.sourceType = .camera
            } else {
                picker.sourceType = .photoLibrary
            }
            
            picker.allowsEditing = sizeType.contains("compressed")
            
            // 保存 completion 以便后续调用
            ImagePickerManager.shared.completion = completion
            ImagePickerManager.shared.count = count
        }
    }
    
    /// 保存图片到相册
    public func saveImageToPhotos(_ options: [String: Any], completion: @escaping (Result<[String: Any], Error>) -> Void) {
        guard let filePath = options["filePath"] as? String else {
            completion(.failure(SystemError.invalidParameter))
            return
        }
        
        guard let image = UIImage(contentsOfFile: filePath) else {
            completion(.failure(SystemError.fileNotFound))
            return
        }
        
        UIImageWriteToPhotosAlbum(image, nil, nil, nil)
        completion(.success([:]))
    }
    
    /// 获取剪贴板
    public func getClipboardData() -> String? {
        return UIPasteboard.general.string
    }
    
    /// 设置剪贴板
    public func setClipboardData(_ options: [String: Any]) {
        if let data = options["data"] as? String {
            UIPasteboard.general.string = data
        }
    }
    
    /// 调起拨打电话
    public func makePhoneCall(_ options: [String: Any]) {
        guard let phoneNumber = options["phoneNumber"] as? String,
              let url = URL(string: "tel://\(phoneNumber)") else {
            return
        }
        
        DispatchQueue.main.async {
            if UIApplication.shared.canOpenURL(url) {
                UIApplication.shared.open(url)
            }
        }
    }
    
    /// 打开设置
    public func openSetting() {
        DispatchQueue.main.async {
            if let url = URL(string: UIApplication.openSettingsURLString) {
                UIApplication.shared.open(url)
            }
        }
    }
    
    /// 获取用户授权设置
    public func getSetting() -> [String: Any] {
        // 简化实现
        return [:]
    }
    
    /// 设置屏幕亮度
    public func setScreenBrightness(_ options: [String: Any]) {
        if let brightness = options["value"] as? Double {
            UIScreen.main.brightness = CGFloat(brightness)
        }
    }
    
    /// 获取屏幕亮度
    public func getScreenBrightness() -> Double {
        return Double(UIScreen.main.brightness)
    }
    
    /// 设置屏幕常亮
    public func setKeepScreenOn(_ options: [String: Any]) {
        if let keepOn = options["keepOn"] as? Bool {
            UIApplication.shared.isIdleTimerDisabled = keepOn
        }
    }
    
    /// 添加手机震动
    public func vibrate(_ options: [String: Any]) {
        let type = options["type"] as? String ?? "short"
        
        if type == "long" {
            // 长震动
            AudioServicesPlaySystemSound(kSystemSoundID_Vibrate)
        } else {
            // 短震动
            AudioServicesPlaySystemSound(1519)
        }
    }
}

/// 图片选择器管理器
class ImagePickerManager {
    static let shared = ImagePickerManager()
    
    var completion: ((Result<[String: Any], Error>) -> Void)?
    var count: Int = 1
    
    private init() {}
}

/// 系统错误
public enum SystemError: Error {
    case invalidParameter
    case fileNotFound
    case permissionDenied
    case unknown
}

/// AudioServicesPlaySystemSound 需要导入 AudioToolbox
import AudioToolbox
