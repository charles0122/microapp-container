import Foundation
import UIKit
import AudioToolbox

/// 设备管理器
final class DeviceManager {
    
    /// 单例
    static let shared = DeviceManager()
    
    private init() {}
    
    // MARK: - 震动
    
    /// 短震动
    func vibrateShort() {
        // 使用标准震动
        let generator = UIImpactFeedbackGenerator(style: .light)
        generator.prepare()
        generator.impactOccurred()
        
        Logger.log("Vibrate short", level: .debug)
    }
    
    /// 长震动
    func vibrateLong() {
        // 使用更强力的震动
        let generator = UIImpactFeedbackGenerator(style: .heavy)
        generator.prepare()
        generator.impactOccurred()
        
        Logger.log("Vibrate long", level: .debug)
    }
    
    /// 成功震动
    func vibrateSuccess() {
        let generator = UINotificationFeedbackGenerator()
        generator.prepare()
        generator.notificationOccurred(.success)
    }
    
    /// 警告震动
    func vibrateWarning() {
        let generator = UINotificationFeedbackGenerator()
        generator.prepare()
        generator.notificationOccurred(.warning)
    }
    
    /// 错误震动
    func vibrateError() {
        let generator = UINotificationFeedbackGenerator()
        generator.prepare()
        generator.notificationOccurred(.error)
    }
    
    // MARK: - 设备信息
    
    /// 获取设备名称
    var deviceName: String {
        return UIDevice.current.name
    }
    
    /// 获取设备型号
    var deviceModel: String {
        return UIDevice.current.model
    }
    
    /// 获取系统名称
    var systemName: String {
        return UIDevice.current.systemName
    }
    
    /// 获取系统版本
    var systemVersion: String {
        return UIDevice.current.systemVersion
    }
    
    /// 获取屏幕尺寸
    var screenSize: CGSize {
        return UIScreen.main.bounds.size
    }
    
    /// 获取屏幕分辨率
    var screenScale: CGFloat {
        return UIScreen.main.scale
    }
    
    /// 获取设备标识符
    var deviceIdentifier: String {
        if let identifier = UIDevice.current.identifierForVendor {
            return identifier.uuidString
        }
        return "unknown"
    }
    
    /// 获取电池状态
    var batteryState: UIDevice.BatteryState {
        UIDevice.current.isBatteryMonitoringEnabled = true
        return UIDevice.current.batteryState
    }
    
    /// 获取电池电量
    var batteryLevel: Float {
        UIDevice.current.isBatteryMonitoringEnabled = true
        return UIDevice.current.batteryLevel
    }
    
    /// 是否正在充电
    var isCharging: Bool {
        let state = batteryState
        return state == .charging || state == .full
    }
    
    // MARK: - 内存信息
    
    /// 获取可用内存
    var availableMemory: UInt64 {
        var info = mach_task_basic_info()
        var count = mach_msg_type_number_t(MemoryLayout<mach_task_basic_info>.size) / 4
        
        let result = withUnsafeMutablePointer(to: &info) {
            $0.withMemoryRebound(to: integer_t.self, capacity: 1) {
                task_info(mach_task_self_, task_flavor_t(MACH_TASK_BASIC_INFO), $0, &count)
            }
        }
        
        if result == KERN_SUCCESS {
            return ProcessInfo.processInfo.physicalMemory - UInt64(info.resident_size)
        }
        
        return 0
    }
    
    /// 获取已用内存
    var usedMemory: UInt64 {
        var info = mach_task_basic_info()
        var count = mach_msg_type_number_t(MemoryLayout<mach_task_basic_info>.size) / 4
        
        let result = withUnsafeMutablePointer(to: &info) {
            $0.withMemoryRebound(to: integer_t.self, capacity: 1) {
                task_info(mach_task_self_, task_flavor_t(MACH_TASK_BASIC_INFO), $0, &count)
            }
        }
        
        if result == KERN_SUCCESS {
            return UInt64(info.resident_size)
        }
        
        return 0
    }
    
    // MARK: - 磁盘信息
    
    /// 获取磁盘总空间
    var totalDiskSpace: Int64 {
        do {
            let attributes = try FileManager.default.attributesOfFileSystem(forPath: NSHomeDirectory())
            if let space = attributes[.systemSize] as? Int64 {
                return space
            }
        } catch {
            Logger.log("Failed to get disk space: \(error.localizedDescription)", level: .error)
        }
        return 0
    }
    
    /// 获取磁盘可用空间
    var availableDiskSpace: Int64 {
        do {
            let attributes = try FileManager.default.attributesOfFileSystem(forPath: NSHomeDirectory())
            if let space = attributes[.systemFreeSize] as? Int64 {
                return space
            }
        } catch {
            Logger.log("Failed to get available disk space: \(error.localizedDescription)", level: .error)
        }
        return 0
    }
    
    /// 获取磁盘已用空间
    var usedDiskSpace: Int64 {
        return totalDiskSpace - availableDiskSpace
    }
}
