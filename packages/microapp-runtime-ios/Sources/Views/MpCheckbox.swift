import UIKit

/// MpCheckbox - 复选框组件
public class MpCheckboxView: UIControl {
    
    public var isChecked: Bool = false {
        didSet {
            setNeedsDisplay()
            onCheckedChange?(isChecked)
        }
    }
    
    public var value: String = ""
    public var disabled: Bool = false {
        didSet {
            isUserInteractionEnabled = !disabled
            alpha = disabled ? 0.5 : 1.0
        }
    }
    
    public var onCheckedChange: ((Bool) -> Void)?
    
    public override init(frame: CGRect) {
        super.init(frame: frame)
        setupCheckbox()
    }
    
    public required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupCheckbox()
    }
    
    private func setupCheckbox() {
        addTarget(self, action: #selector(handleTap), for: .touchUpInside)
        backgroundColor = .clear
    }
    
    @objc private func handleTap() {
        if !disabled {
            isChecked.toggle()
            sendActions(for: .valueChanged)
        }
    }
    
    public override func draw(_ rect: CGRect) {
        guard let context = UIGraphicsGetCurrentContext() else { return }
        
        let size = min(rect.width, rect.height)
        let rect = CGRect(x: (rect.width - size) / 2, y: (rect.height - size) / 2, width: size, height: size)
        
        // 绘制边框
        let cornerRadius: CGFloat = 3
        let borderRect = rect.insetBy(dx: 1.5, dy: 1.5)
        let borderPath = UIBezierPath(roundedRect: borderRect, cornerRadius: cornerRadius)
        
        if isChecked {
            context.setFillColor(UIColor(red: 0, green: 0.478, blue: 1, alpha: 1).cgColor)
            context.addPath(borderPath.cgPath)
            context.fillPath()
        } else {
            context.setStrokeColor(UIColor.lightGray.cgColor)
            context.setLineWidth(1)
            context.addPath(borderPath.cgPath)
            context.strokePath()
        }
        
        // 绘制勾选标记
        if isChecked {
            let checkPath = UIBezierPath()
            let centerX = rect.midX
            let centerY = rect.midY
            let scale: CGFloat = 0.4
            
            checkPath.move(to: CGPoint(x: centerX - size * 0.25 * scale * 2, y: centerY))
            checkPath.addLine(to: CGPoint(x: centerX - size * 0.05 * scale, y: centerY + size * 0.2 * scale * 2))
            checkPath.addLine(to: CGPoint(x: centerX + size * 0.25 * scale * 2, y: centerY - size * 0.2 * scale * 2))
            
            context.setStrokeColor(UIColor.white.cgColor)
            context.setLineWidth(1.5)
            context.setLineCap(.round)
            context.setLineJoin(.round)
            context.addPath(checkPath.cgPath)
            context.strokePath()
        }
    }
    
    public override var intrinsicContentSize: CGSize {
        return CGSize(width: 22, height: 22)
    }
}

/// MpCheckbox 扩展
extension MpCheckbox {
    public static func create(checked: Bool = false, value: String = "") -> MpCheckbox {
        let checkbox = MpCheckbox()
        checkbox.isChecked = checked
        checkbox.value = value
        return checkbox
    }
}
