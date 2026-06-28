import UIKit

/// MpText - 文本组件
public class MpTextView: UILabel {
    
    public override init(frame: CGRect) {
        super.init(frame: frame)
        setupText()
    }
    
    public required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupText()
    }
    
    private func setupText() {
        font = UIFont.systemFont(ofSize: 14)
        textColor = .black
        numberOfLines = 0
        lineBreakMode = .byWordWrapping
    }
}

/// MpText 快捷构造函数
extension MpText {
    public static func create(with text: String? = nil) -> MpText {
        let label = MpText()
        label.text = text
        return label
    }
}
