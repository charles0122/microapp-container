import UIKit

/// UI API
public class UIAPI: RuntimeAPI {
    
    private weak var runtime: MicroAppRuntime?
    
    public init() {}
    
    public func register(in runtime: MicroAppRuntime) {
        self.runtime = runtime
    }
    
    /// 显示 Toast
    public func showToast(_ options: [String: Any]) {
        guard let title = options["title"] as? String else { return }
        let duration = options["duration"] as? Double ?? 2.0
        let icon = options["icon"] as? String
        let image = options["image"] as? String
        let mask = options["mask"] as? Bool ?? false
        
        DispatchQueue.main.async {
            ToastManager.shared.show(
                title: title,
                icon: icon,
                image: image,
                duration: duration,
                mask: mask
            )
        }
    }
    
    /// 隐藏 Toast
    public func hideToast() {
        DispatchQueue.main.async {
            ToastManager.shared.hide()
        }
    }
    
    /// 显示 Loading
    public func showLoading(_ options: [String: Any]) {
        let title = options["title"] as? String ?? "加载中"
        let mask = options["mask"] as? Bool ?? false
        
        DispatchQueue.main.async {
            LoadingManager.shared.show(title: title, mask: mask)
        }
    }
    
    /// 隐藏 Loading
    public func hideLoading() {
        DispatchQueue.main.async {
            LoadingManager.shared.hide()
        }
    }
    
    /// 显示 Modal
    public func showModal(_ options: [String: Any], completion: ((Result<[String: Any], Error>) -> Void)?) {
        let title = options["title"] as? String ?? ""
        let content = options["content"] as? String ?? ""
        let showCancel = options["showCancel"] as? Bool ?? true
        let cancelText = options["cancelText"] as? String ?? "取消"
        let confirmText = options["confirmText"] as? String ?? "确定"
        
        DispatchQueue.main.async {
            ModalManager.shared.show(
                title: title,
                content: content,
                showCancel: showCancel,
                cancelText: cancelText,
                confirmText: confirmText,
                completion: completion
            )
        }
    }
    
    /// 显示 ActionSheet
    public func showActionSheet(_ options: [String: Any], completion: ((Result<[String: Any], Error>) -> Void)?) {
        let itemList = options["itemList"] as? [String] ?? []
        let itemColor = options["itemColor"] as? String
        
        DispatchQueue.main.async {
            ActionSheetManager.shared.show(
                itemList: itemList,
                itemColor: itemColor,
                completion: completion
            )
        }
    }
}

/// Toast 管理器
class ToastManager {
    static let shared = ToastManager()
    
    private var toastView: UIView?
    
    private init() {}
    
    func show(title: String, icon: String?, image: String?, duration: Double, mask: Bool) {
        hide()
        
        let container = UIView()
        container.backgroundColor = UIColor.black.withAlphaComponent(0.7)
        container.layer.cornerRadius = 8
        container.clipsToBounds = true
        
        let label = UILabel()
        label.text = title
        label.textColor = .white
        label.font = UIFont.systemFont(ofSize: 14)
        label.textAlignment = .center
        label.numberOfLines = 0
        
        container.addSubview(label)
        label.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            label.topAnchor.constraint(equalTo: container.topAnchor, constant: 12),
            label.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: 16),
            label.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -16),
            label.bottomAnchor.constraint(equalTo: container.bottomAnchor, constant: -12)
        ])
        
        if let keyWindow = UIApplication.shared.connectedScenes
            .compactMap({ $0 as? UIWindowScene })
            .flatMap({ $0.windows })
            .first(where: { $0.isKeyWindow }) {
            keyWindow.addSubview(container)
            container.translatesAutoresizingMaskIntoConstraints = false
            NSLayoutConstraint.activate([
                container.centerXAnchor.constraint(equalTo: keyWindow.centerXAnchor),
                container.bottomAnchor.constraint(equalTo: keyWindow.safeAreaLayoutGuide.bottomAnchor, constant: -100)
            ])
        }
        
        toastView = container
        
        DispatchQueue.main.asyncAfter(deadline: .now() + duration) {
            self.hide()
        }
    }
    
    func hide() {
        toastView?.removeFromSuperview()
        toastView = nil
    }
}

/// Loading 管理器
class LoadingManager {
    static let shared = LoadingManager()
    
    private var loadingView: UIView?
    private var maskView: UIView?
    
    private init() {}
    
    func show(title: String, mask: Bool) {
        hide()
        
        if mask {
            let mask = UIView()
            mask.backgroundColor = UIColor.black.withAlphaComponent(0.3)
            if let keyWindow = UIApplication.shared.connectedScenes
                .compactMap({ $0 as? UIWindowScene })
                .flatMap({ $0.windows })
                .first(where: { $0.isKeyWindow }) {
                keyWindow.addSubview(mask)
                mask.frame = keyWindow.bounds
            }
            maskView = mask
        }
        
        let container = UIView()
        container.backgroundColor = UIColor.black.withAlphaComponent(0.7)
        container.layer.cornerRadius = 8
        
        let indicator = UIActivityIndicatorView(style: .medium)
        indicator.color = .white
        indicator.startAnimating()
        
        let label = UILabel()
        label.text = title
        label.textColor = .white
        label.font = UIFont.systemFont(ofSize: 14)
        
        let stack = UIStackView(arrangedSubviews: [indicator, label])
        stack.axis = .horizontal
        stack.spacing = 8
        stack.alignment = .center
        
        container.addSubview(stack)
        stack.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: container.topAnchor, constant: 16),
            stack.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: 20),
            stack.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -20),
            stack.bottomAnchor.constraint(equalTo: container.bottomAnchor, constant: -16)
        ])
        
        if let keyWindow = UIApplication.shared.connectedScenes
            .compactMap({ $0 as? UIWindowScene })
            .flatMap({ $0.windows })
            .first(where: { $0.isKeyWindow }) {
            keyWindow.addSubview(container)
            container.translatesAutoresizingMaskIntoConstraints = false
            NSLayoutConstraint.activate([
                container.centerXAnchor.constraint(equalTo: keyWindow.centerXAnchor),
                container.centerYAnchor.constraint(equalTo: keyWindow.centerYAnchor)
            ])
        }
        
        loadingView = container
    }
    
    func hide() {
        loadingView?.removeFromSuperview()
        loadingView = nil
        maskView?.removeFromSuperview()
        maskView = nil
    }
}

/// Modal 管理器
class ModalManager {
    static let shared = ModalManager()
    
    private init() {}
    
    func show(title: String, content: String, showCancel: Bool, cancelText: String, confirmText: String, completion: ((Result<[String: Any], Error>) -> Void)?) {
        let alert = UIAlertController(title: title, message: content, preferredStyle: .alert)
        
        if showCancel {
            alert.addAction(UIAlertAction(title: cancelText, style: .cancel) { _ in
                completion?(.success(["cancel": true]))
            })
        }
        
        alert.addAction(UIAlertAction(title: confirmText, style: .default) { _ in
            completion?(.success(["confirm": true]))
        })
        
        if let keyWindow = UIApplication.shared.connectedScenes
            .compactMap({ $0 as? UIWindowScene })
            .flatMap({ $0.windows })
            .first(where: { $0.isKeyWindow }),
           let rootVC = keyWindow.rootViewController {
            var topVC = rootVC
            while let presented = topVC.presentedViewController {
                topVC = presented
            }
            topVC.present(alert, animated: true)
        }
    }
}

/// ActionSheet 管理器
class ActionSheetManager {
    static let shared = ActionSheetManager()
    
    private init() {}
    
    func show(itemList: [String], itemColor: String?, completion: ((Result<[String: Any], Error>) -> Void)?) {
        let alert = UIAlertController(title: nil, message: nil, preferredStyle: .actionSheet)
        
        for (index, item) in itemList.enumerated() {
            alert.addAction(UIAlertAction(title: item, style: .default) { _ in
                completion?(.success(["tapIndex": index]))
            })
        }
        
        alert.addAction(UIAlertAction(title: "取消", style: .cancel) { _ in
            completion?(.success(["cancel": true]))
        })
        
        if let keyWindow = UIApplication.shared.connectedScenes
            .compactMap({ $0 as? UIWindowScene })
            .flatMap({ $0.windows })
            .first(where: { $0.isKeyWindow }),
           let rootVC = keyWindow.rootViewController {
            var topVC = rootVC
            while let presented = topVC.presentedViewController {
                topVC = presented
            }
            topVC.present(alert, animated: true)
        }
    }
}
