import UIKit

/// MpInput - 输入框组件
public class MpInputView: UITextField {
    
    public var mp_inputType: String = "text" {
        didSet {
            updateInputType()
        }
    }
    
    public override init(frame: CGRect) {
        super.init(frame: frame)
        setupInput()
    }
    
    public required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupInput()
    }
    
    private func setupInput() {
        font = UIFont.systemFont(ofSize: 16)
        textColor = .black
        borderStyle = .none
        clearButtonMode = .whileEditing
        addTarget(self, action: #selector(textDidChange), for: .editingChanged)
    }
    
    private func updateInputType() {
        switch mp_inputType {
        case "text":
            keyboardType = .default
            isSecureTextEntry = false
        case "number":
            keyboardType = .numberPad
        case "digit":
            keyboardType = .decimalPad
        case "idcard":
            keyboardType = .default
        case "password":
            keyboardType = .default
            isSecureTextEntry = true
        default:
            keyboardType = .default
        }
    }
    
    @objc private func textDidChange() {
        // 触发输入事件
        NotificationCenter.default.post(
            name: .mpInputChanged,
            object: self,
            userInfo: ["value": text ?? ""]
        )
    }
}

/// MpInput 通知名称
extension Notification.Name {
    public static let mpInputChanged = Notification.Name("MpInputChanged")
}

/// MpInput 扩展
extension MpInput {
    public static func create(placeholder: String? = nil, type: String = "text") -> MpInput {
        let input = MpInput()
        input.placeholder = placeholder
        input.mp_inputType = type
        return input
    }
}
