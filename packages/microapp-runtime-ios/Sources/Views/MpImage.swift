import UIKit

/// MpImage - 图片组件
public class MpImageView: UIImageView {
    
    public var mp_mode: String = "scaleToFill" {
        didSet {
            updateContentMode()
        }
    }
    
    public var mp_lazyLoad: Bool = false
    
    public override init(frame: CGRect) {
        super.init(frame: frame)
        setupImage()
    }
    
    public required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupImage()
    }
    
    private func setupImage() {
        contentMode = .scaleToFill
        clipsToBounds = true
        isUserInteractionEnabled = true
    }
    
    private func updateContentMode() {
        switch mp_mode {
        case "scaleToFill":
            contentMode = .scaleToFill
        case "aspectFit":
            contentMode = .scaleAspectFit
        case "aspectFill":
            contentMode = .scaleAspectFill
            clipsToBounds = true
        case "widthFix":
            contentMode = .left
        case "heightFix":
            contentMode = .top
        case "top":
            contentMode = .top
        case "bottom":
            contentMode = .bottom
        case "left":
            contentMode = .left
        case "right":
            contentMode = .right
        case "center":
            contentMode = .center
        default:
            contentMode = .scaleToFill
        }
    }
    
    public func mp_loadImage(_ src: String) {
        if src.isEmpty {
            return
        }
        
        // 支持本地路径和网络 URL
        if src.hasPrefix("http://") || src.hasPrefix("https://") {
            loadFromNetwork(src)
        } else if src.hasPrefix("/") {
            loadFromLocal(src)
        } else {
            // 相对路径
            loadFromLocal(src)
        }
    }
    
    private func loadFromNetwork(_ urlString: String) {
        guard let url = URL(string: urlString) else { return }
        
        // 检查缓存
        if let cachedImage = ImageCache.shared.getImage(forKey: urlString) {
            self.image = cachedImage
            return
        }
        
        URLSession.shared.dataTask(with: url) { [weak self] data, _, error in
            guard let data = data, error == nil,
                  let image = UIImage(data: data) else {
                return
            }
            
            // 缓存图片
            ImageCache.shared.setImage(image, forKey: urlString)
            
            DispatchQueue.main.async {
                self?.image = image
            }
        }.resume()
    }
    
    private func loadFromLocal(_ path: String) {
        if FileManager.default.fileExists(atPath: path) {
            image = UIImage(contentsOfFile: path)
        }
    }
}

/// 图片缓存
class ImageCache {
    static let shared = ImageCache()
    
    private let cache = NSCache<NSString, UIImage>()
    
    private init() {
        cache.countLimit = 100
        cache.totalCostLimit = 50 * 1024 * 1024 // 50MB
    }
    
    func getImage(forKey key: String) -> UIImage? {
        return cache.object(forKey: key as NSString)
    }
    
    func setImage(_ image: UIImage, forKey key: String) {
        cache.setObject(image, forKey: key as NSString)
    }
    
    func removeImage(forKey key: String) {
        cache.removeObject(forKey: key as NSString)
    }
    
    func clearCache() {
        cache.removeAllObjects()
    }
}

/// MpImage 扩展
extension MpImage {
    public static func create(src: String? = nil, mode: String = "scaleToFill") -> MpImage {
        let imageView = MpImage()
        imageView.mp_mode = mode
        if let src = src {
            imageView.mp_loadImage(src)
        }
        return imageView
    }
}
