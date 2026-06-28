import UIKit

/// MpScrollView - 滚动视图组件
public class MpScrollViewView: UIScrollView {
    
    public var mp_scrollX: Bool = false {
        didSet {
            showsHorizontalScrollIndicator = mp_scrollX
            alwaysBounceHorizontal = mp_scrollX
        }
    }
    
    public var mp_scrollY: Bool = false {
        didSet {
            showsVerticalScrollIndicator = mp_scrollY
            alwaysBounceVertical = mp_scrollY
        }
    }
    
    public var mp_refresherEnabled: Bool = false {
        didSet {
            if mp_refresherEnabled {
                setupRefreshControl()
            } else {
                refreshControl = nil
            }
        }
    }
    
    private var refresherTarget: Any?
    private var refresherAction: Selector?
    
    public override init(frame: CGRect) {
        super.init(frame: frame)
        setupScrollView()
    }
    
    public required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupScrollView()
    }
    
    private func setupScrollView() {
        showsHorizontalScrollIndicator = false
        showsVerticalScrollIndicator = false
        alwaysBounceVertical = true
        alwaysBounceHorizontal = false
        decelerationRate = .fast
    }
    
    private func setupRefreshControl() {
        let refreshControl = UIRefreshControl()
        refreshControl.addTarget(self, action: #selector(handleRefresh), for: .valueChanged)
        self.refreshControl = refreshControl
    }
    
    @objc private func handleRefresh() {
        if let target = refresherTarget, let action = refresherAction {
            UIApplication.shared.sendAction(action, to: target, from: self, for: nil)
        }
    }
    
    public func setRefresher(target: Any, action: Selector) {
        refresherTarget = target
        refresherAction = action
    }
    
    /// 结束下拉刷新
    public func endRefreshing() {
        refreshControl?.endRefreshing()
    }
    
    /// 滚动到指定位置
    public func scrollTo(x: CGFloat, y: CGFloat, animated: Bool = true) {
        setContentOffset(CGPoint(x: x, y: y), animated: animated)
    }
    
    /// 获取滚动位置
    public func getScrollPosition() -> (scrollLeft: CGFloat, scrollTop: CGFloat) {
        return (contentOffset.x, contentOffset.y)
    }
}

/// MpScrollView 扩展
extension MpScrollView {
    public static func create(scrollX: Bool = false, scrollY: Bool = true) -> MpScrollView {
        let scrollView = MpScrollView()
        scrollView.mp_scrollX = scrollX
        scrollView.mp_scrollY = scrollY
        return scrollView
    }
}
