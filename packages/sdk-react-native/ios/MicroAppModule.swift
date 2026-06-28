//
//  MicroAppModule.swift
//  MicroAppSDK
//
//  MicroApp Native Module for React Native
//

import Foundation

@objc(MicroAppModule)
class MicroAppModule: NSObject {
    
    private var config: [String: Any] = [:]
    private var currentAppletId: String?
    private var preloadCache: Set<String> = []
    private var storage: [String: Any] = [:]
    
    override init() {
        super.init()
        loadStorage()
    }
    
    @objc
    static func requiresMainQueueSetup() -> Bool {
        return true
    }
    
    // MARK: - SDK Initialization
    
    @objc
    func initSDK(_ config: NSDictionary, resolver: @escaping RCTPromiseResolveBlock, rejecter: @escaping RCTPromiseRejectBlock) {
        DispatchQueue.main.async { [weak self] in
            guard let self = self else { return }
            
            self.config = config as? [String: Any] ?? [:]
            
            let appId = config["appId"] as? String ?? ""
            let appSecret = config["appSecret"] as? String ?? ""
            let serverUrl = config["serverUrl"] as? String ?? ""
            let debug = config["debug"] as? Bool ?? false
            
            if appId.isEmpty || appSecret.isEmpty || serverUrl.isEmpty {
                rejecter("INVALID_CONFIG", "appId, appSecret, and serverUrl are required", nil)
                return
            }
            
            NSLog("[MicroAppSDK] Initialized with appId: \(appId), debug: \(debug)")
            
            resolver([
                "success": true,
                "appId": appId,
                "serverUrl": serverUrl
            ])
        }
    }
    
    // MARK: - Applet Management
    
    @objc
    func launchApplet(_ appletId: String, options: NSDictionary?, resolver: @escaping RCTPromiseResolveBlock, rejecter: @escaping RCTPromiseRejectBlock) {
        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            guard let self = self else { return }
            
            guard !appletId.isEmpty else {
                rejecter("INVALID_APPLET_ID", "appletId is required", nil)
                return
            }
            
            // Simulate network delay
            Thread.sleep(forTimeInterval: 0.5)
            
            self.currentAppletId = appletId
            
            var result: [String: Any] = [
                "id": appletId,
                "name": "Applet_\(appletId)",
                "version": "1.0.0",
                "status": "running"
            ]
            
            if let options = options {
                result["launchOptions"] = options
            }
            
            // Remove from preload cache if present
            self.preloadCache.remove(appletId)
            
            DispatchQueue.main.async {
                NSLog("[MicroAppSDK] Launched applet: \(appletId)")
                resolver(result)
            }
        }
    }
    
    @objc
    func closeApplet(_ resolver: @escaping RCTPromiseResolveBlock, rejecter: @escaping RCTPromiseRejectBlock) {
        DispatchQueue.main.async { [weak self] in
            guard let self = self else { return }
            
            if let appletId = self.currentAppletId {
                NSLog("[MicroAppSDK] Closed applet: \(appletId)")
            }
            
            self.currentAppletId = nil
            
            resolver(["success": true])
        }
    }
    
    @objc
    func preloadApplet(_ appletId: String, resolver: @escaping RCTPromiseResolveBlock, rejecter: @escaping RCTPromiseRejectBlock) {
        DispatchQueue.global(qos: .background).async { [weak self] in
            guard let self = self else { return }
            
            guard !appletId.isEmpty else {
                rejecter("INVALID_APPLET_ID", "appletId is required", nil)
                return
            }
            
            // Simulate preload
            Thread.sleep(forTimeInterval: 0.3)
            
            self.preloadCache.insert(appletId)
            
            DispatchQueue.main.async {
                NSLog("[MicroAppSDK] Preloaded applet: \(appletId)")
                resolver(["success": true, "cached": true])
            }
        }
    }
    
    // MARK: - Cache Management
    
    @objc
    func clearCache(_ resolver: @escaping RCTPromiseResolveBlock, rejecter: @escaping RCTPromiseRejectBlock) {
        DispatchQueue.global(qos: .background).async { [weak self] in
            guard let self = self else { return }
            
            self.preloadCache.removeAll()
            self.storage.removeAll()
            
            DispatchQueue.main.async {
                NSLog("[MicroAppSDK] Cache cleared")
                resolver(["success": true])
            }
        }
    }
    
    // MARK: - Storage
    
    @objc
    func getStorage(_ key: String, resolver: @escaping RCTPromiseResolveBlock, rejecter: @escaping RCTPromiseRejectBlock) {
        DispatchQueue.main.async { [weak self] in
            guard let self = self else { return }
            
            let value = self.storage[key]
            resolver(value)
        }
    }
    
    @objc
    func setStorage(_ value: Any, forKey key: String, resolver: @escaping RCTPromiseResolveBlock, rejecter: @escaping RCTPromiseRejectBlock) {
        DispatchQueue.main.async { [weak self] in
            guard let self = self else { return }
            
            self.storage[key] = value
            self.saveStorage()
            
            resolver(["success": true])
        }
    }
    
    @objc
    func removeStorage(_ key: String, resolver: @escaping RCTPromiseResolveBlock, rejecter: @escaping RCTPromiseRejectBlock) {
        DispatchQueue.main.async { [weak self] in
            guard let self = self else { return }
            
            self.storage.removeValue(forKey: key)
            self.saveStorage()
            
            resolver(["success": true])
        }
    }
    
    // MARK: - System Info
    
    @objc
    func getSystemInfo(_ resolver: @escaping RCTPromiseResolveBlock, rejecter: @escaping RCTPromiseRejectBlock) {
        DispatchQueue.main.async {
            let device = UIDevice.current
            let screen = UIScreen.main
            
            resolver([
                "brand": "Apple",
                "model": device.model,
                "platform": "ios",
                "system": device.systemName,
                "version": device.systemVersion,
                "language": Locale.current.languageCode ?? "zh",
                "pixelRatio": screen.scale,
                "screenWidth": screen.bounds.width,
                "screenHeight": screen.bounds.height,
                "windowWidth": screen.bounds.width,
                "windowHeight": screen.bounds.height - (screen.bounds.height - screen.workAreaSize.height),
                "statusBarHeight": screen.workAreaInsets.top,
                "navigationBarHeight": 44
            ])
        }
    }
    
    @objc
    func getDeviceInfo(_ resolver: @escaping RCTPromiseResolveBlock, rejecter: @escaping RCTPromiseRejectBlock) {
        DispatchQueue.main.async {
            let device = UIDevice.current
            
            resolver([
                "brand": "Apple",
                "model": device.model,
                "deviceType": "phone",
                "system": device.systemName
            ])
        }
    }
    
    // MARK: - UI Actions
    
    @objc
    func showLoading(_ title: String, mask: Bool, resolver: @escaping RCTPromiseResolveBlock, rejecter: @escaping RCTPromiseRejectBlock) {
        DispatchQueue.main.async {
            NSLog("[MicroAppSDK] Show loading: \(title), mask: \(mask)")
            resolver(["success": true])
        }
    }
    
    @objc
    func hideLoading(_ resolver: @escaping RCTPromiseResolveBlock, rejecter: @escaping RCTPromiseRejectBlock) {
        DispatchQueue.main.async {
            NSLog("[MicroAppSDK] Hide loading")
            resolver(["success": true])
        }
    }
    
    @objc
    func showToast(_ title: String, icon: String, duration: Double, resolver: @escaping RCTPromiseResolveBlock, rejecter: @escaping RCTPromiseRejectBlock) {
        DispatchQueue.main.async {
            NSLog("[MicroAppSDK] Show toast: \(title), icon: \(icon), duration: \(duration)")
            resolver(["success": true])
        }
    }
    
    // MARK: - Navigation
    
    @objc
    func navigateTo(_ url: String, resolver: @escaping RCTPromiseResolveBlock, rejecter: @escaping RCTPromiseRejectBlock) {
        DispatchQueue.main.async {
            NSLog("[MicroAppSDK] Navigate to: \(url)")
            resolver(["success": true])
        }
    }
    
    @objc
    func redirectTo(_ url: String, resolver: @escaping RCTPromiseResolveBlock, rejecter: @escaping RCTPromiseRejectBlock) {
        DispatchQueue.main.async {
            NSLog("[MicroAppSDK] Redirect to: \(url)")
            resolver(["success": true])
        }
    }
    
    @objc
    func navigateBack(_ delta: Double, resolver: @escaping RCTPromiseResolveBlock, rejecter: @escaping RCTPromiseRejectBlock) {
        DispatchQueue.main.async {
            NSLog("[MicroAppSDK] Navigate back: \(delta)")
            resolver(["success": true])
        }
    }
    
    @objc
    func switchTab(_ url: String, resolver: @escaping RCTPromiseResolveBlock, rejecter: @escaping RCTPromiseRejectBlock) {
        DispatchQueue.main.async {
            NSLog("[MicroAppSDK] Switch tab: \(url)")
            resolver(["success": true])
        }
    }
    
    @objc
    func getCurrentPage(_ resolver: @escaping RCTPromiseResolveBlock, rejecter: @escaping RCTPromiseRejectBlock) {
        DispatchQueue.main.async {
            resolver("/pages/index/index")
        }
    }
    
    // MARK: - Private Methods
    
    private func loadStorage() {
        if let data = UserDefaults.standard.data(forKey: "MicroAppSDK_storage"),
           let dict = try? JSONSerialization.jsonObject(with: data) as? [String: Any] {
            self.storage = dict
        }
    }
    
    private func saveStorage() {
        if let data = try? JSONSerialization.data(withJSONObject: storage) {
            UserDefaults.standard.set(data, forKey: "MicroAppSDK_storage")
        }
    }
}
