import UIKit

/// MpButton - 按钮组件
public class MpButtonView: UIButton {
    
    public var mp_buttonSize: String = "default" {
        didSet {
            updateSize()
        }
    }
    
    public var mp_buttonType: String = "default" {
        didSet {
            updateType()
        }
    }
    
    private var loadingIndicator: UIActivityIndicatorView?
    
    public override init(frame: CGRect) {
        super.init(frame: frame)
        setupButton()
    }
    
    public required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupButton()
    }
    
    private func setupButton() {
        titleLabel?.font = UIFont.systemFont(ofSize: 16)
        setTitleColor(UIColor(red: 0, green: 0.478, blue: 1, alpha: 1), for: .normal)
        backgroundColor = .white
        layer.cornerRadius = 4
        clipsToBounds = true
        layer.borderWidth = 0.5
        layer.borderColor = UIColor.lightGray.cgColor
    }
    
    private func updateSize() {
        switch mp_buttonSize {
        case "mini":
            titleLabel?.font = UIFont.systemFont(ofSize: 13)
            contentEdgeInsets = UIEdgeInsets(top: 4, left: 8, bottom: 4, right: 8)
        default:
            titleLabel?.font = UIFont.systemFont(ofSize: 16)
            contentEdgeInsets = UIEdgeInsets(top: 8, left: 16, bottom: 8, right: 16)
        }
    }
    
    private func updateType() {
        switch mp_buttonType {
        case "primary":
            backgroundColor = UIColor(red: 0, green: 0.478, blue: 1, alpha: 1)
            setTitleColor(.white, for: .normal)
            layer.borderWidth = 0
        case "default":
            backgroundColor = .white
            setTitleColor(.black, for: .normal)
            layer.borderWidth = 0.5
            layer.borderColor = UIColor.lightGray.cgColor
        case "warn":
            backgroundColor = UIColor(red: 1, green: 0.078, blue: 0.078, alpha: 1)
            setTitleColor(.white, for: .normal)
            layer.borderWidth = 0
        default:
            break
        }
    }
    
    public func showsLoadingIndicator() {
        if loadingIndicator == nil {
            let indicator = UIActivityIndicatorView(style: .medium)
            indicator.hidesWhenStopped = true
            indicator.color = mp_buttonType == "primary" ? .white : UIColor(red: 0, green: 0.478, blue: 1, alpha: 1)
            addSubview(indicator)
            indicator.translatesAutoresizingMaskIntoConstraints = false
            NSLayoutConstraint.activate([
                indicator.centerXAnchor.constraint(equalTo: centerXAnchor),
                indicator.centerYAnchor.constraint(equalTo: centerYAnchor)
            ])
            loadingIndicator = indicator
        }
        loadingIndicator?.startAnimating()
        isEnabled = false
        titleLabel?.alpha = 0
    }
    
    public func hidesLoadingIndicator() {
        loadingIndicator?.stopAnimating()
        isEnabled = true
        titleLabel?.alpha = 1
    }
}

/// MpButton 扩展
extension MpButton {
    public static func create(title: String, type: String = "default") -> MpButton {
        let button = MpButton(type: .system)
        button.setTitle(title, for: .normal)
        button.mp_buttonType = type
        return button
    }
}
