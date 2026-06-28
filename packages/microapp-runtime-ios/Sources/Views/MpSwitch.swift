import UIKit

/// MpSwitch - 开关组件
public class MpSwitchView: UISwitch {
    
    public var mp_color: UIColor = UIColor(red: 0, green: 0.478, blue: 1, alpha: 1) {
        didSet {
            onTintColor = mp_color
        }
    }
    
    public override init(frame: CGRect) {
        super.init(frame: frame)
        setupSwitch()
    }
    
    public required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupSwitch()
    }
    
    private func setupSwitch() {
        onTintColor = mp_color
        addTarget(self, action: #selector(valueDidChange), for: .valueChanged)
    }
    
    @objc private func valueDidChange() {
        NotificationCenter.default.post(
            name: .mpSwitchChanged,
            object: self,
            userInfo: ["value": isOn]
        )
    }
}

/// MpSwitch 通知名称
extension Notification.Name {
    public static let mpSwitchChanged = Notification.Name("MpSwitchChanged")
}

/// MpSwitch 扩展
extension MpSwitch {
    public static func create(checked: Bool = false, color: String? = nil) -> MpSwitch {
        let switchControl = MpSwitch()
        switchControl.isOn = checked
        if let color = color {
            switchControl.mp_color = UIColor.mp_fromHex(color)
        }
        return switchControl
    }
}
