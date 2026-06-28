import Foundation

/// 虚拟 DOM 节点
public class VNode {
    public let tag: String
    public var key: String?
    public var attrs: [String: Any]
    public var children: [VNode]
    public var text: String?
    
    public init(tag: String) {
        self.tag = tag
        self.attrs = [:]
        self.children = []
    }
    
    public init(text: String) {
        self.tag = "text"
        self.text = text
        self.attrs = [:]
        self.children = []
    }
    
    public init(element tag: String, attrs: [String: Any] = [:], children: [VNode] = []) {
        self.tag = tag
        self.attrs = attrs
        self.children = children
    }
}

/// 虚拟 DOM 补丁
public enum VNodePatch {
    case replace(VNode)
    case attributes([String: Any])
    case children([[Int: [VNodePatch]]])
    case text(String)
    case insert(Int, VNode)
    case remove(Int)
}

/// 虚拟 DOM 差异算法
public class VDomDiff {
    
    public init() {}
    
    /// 计算差异
    public static func diff(old: VNode?, new: VNode?) -> [VNodePatch] {
        guard let old = old else {
            if let new = new {
                return [.replace(new)]
            }
            return []
        }
        
        guard let new = new else {
            return []
        }
        
        if old.tag != new.tag {
            return [.replace(new)]
        }
        
        var patches: [VNodePatch] = []
        
        // 文本差异
        if old.tag == "text" || new.tag == "text" {
            if old.text != new.text {
                patches.append(.text(new.text ?? ""))
            }
            return patches
        }
        
        // 属性差异
        let attrPatches = diffAttributes(old.attrs, new.attrs)
        if !attrPatches.isEmpty {
            patches.append(.attributes(attrPatches))
        }
        
        // 子节点差异
        let childPatches = diffChildren(old.children, new.children)
        if !childPatches.isEmpty {
            patches.append(.children(childPatches))
        }
        
        return patches
    }
    
    /// 计算属性差异
    public static func diffAttributes(_ old: [String: Any], _ new: [String: Any]) -> [String: Any] {
        var patches: [String: Any] = [:]
        
        for (key, value) in new {
            if !old.keys.contains(key) || !isEqual(old[key], value) {
                patches[key] = value
            }
        }
        
        for key in old.keys where !new.keys.contains(key) {
            patches[key] = NSNull()
        }
        
        return patches
    }
    
    /// 比较两个值是否相等
    private static func isEqual(_ lhs: Any?, _ rhs: Any?) -> Bool {
        if lhs == nil && rhs == nil { return true }
        guard let l = lhs, let r = rhs else { return false }
        
        switch (l, r) {
        case let (lv as Bool, rv as Bool):
            return lv == rv
        case let (lv as Int, rv as Int):
            return lv == rv
        case let (lv as Double, rv as Double):
            return lv == rv
        case let (lv as String, rv as String):
            return lv == rv
        case let (lv as [String: Any], rv as [String: Any]):
            return NSDictionary(dictionary: lv).isEqual(to: rv)
        case let (lv as [Any], rv as [Any]):
            return NSArray(array: lv).isEqual(to: rv)
        default:
            return false
        }
    }
    
    /// 计算子节点差异
    public static func diffChildren(_ old: [VNode], _ new: [VNode]) -> [[Int: [VNodePatch]]] {
        var patches: [[Int: [VNodePatch]]] = Array(repeating: [:], count: max(old.count, new.count))
        
        let minCount = min(old.count, new.count)
        
        for index in 0..<minCount {
            let childPatches = diff(old: old[index], new: new[index])
            if !childPatches.isEmpty {
                patches[index] = [index: childPatches]
            }
        }
        
        // 处理新增的节点
        if new.count > old.count {
            for index in minCount..<new.count {
                patches.append([index: [.replace(new[index])]])
            }
        }
        
        return patches
    }
    
    /// 计算最小编辑距离的最长公共子序列
    public static func lcs(_ old: [VNode], _ new: [VNode]) -> [(Int, Int)] {
        let m = old.count
        let n = new.count
        
        if m == 0 || n == 0 {
            return []
        }
        
        // 简化的 LCS 实现
        var dp = Array(repeating: Array(repeating: 0, count: n + 1), count: m + 1)
        
        for i in 1...m {
            for j in 1...n {
                if old[i-1].tag == new[j-1].tag && old[i-1].key == new[j-1].key {
                    dp[i][j] = dp[i-1][j-1] + 1
                } else {
                    dp[i][j] = max(dp[i-1][j], dp[i][j-1])
                }
            }
        }
        
        // 回溯找到 LCS
        var lcsResult: [(Int, Int)] = []
        var i = m, j = n
        while i > 0 && j > 0 {
            if old[i-1].tag == new[j-1].tag && old[i-1].key == new[j-1].key {
                lcsResult.insert((i-1, j-1), at: 0)
                i -= 1
                j -= 1
            } else if dp[i-1][j] > dp[i][j-1] {
                i -= 1
            } else {
                j -= 1
            }
        }
        
        return lcsResult
    }
}

/// 虚拟 DOM 补丁应用器
public class VDomPatcher {
    
    public init() {}
    
    /// 应用补丁到视图
    public func applyPatches(_ patches: [VNodePatch], to view: UIView) {
        for patch in patches {
            applyPatch(patch, to: view)
        }
    }
    
    private func applyPatch(_ patch: VNodePatch, to view: UIView) {
        switch patch {
        case .replace(let newNode):
            // 替换整个视图
            if let parent = view.superview {
                let newView = createView(from: newNode)
                parent.insertSubview(newView, aboveSubview: view)
                view.removeFromSuperview()
            }
            
        case .attributes(let attrs):
            applyAttributes(attrs, to: view)
            
        case .children:
            // 子节点补丁处理
            break
            
        case .text(let content):
            if let label = view as? UILabel {
                label.text = content
            }
            
        case .insert(_, _), .remove(_):
            break
        }
    }
    
    private func applyAttributes(_ attrs: [String: Any], to view: UIView) {
        for (key, value) in attrs {
            switch key {
            case "hidden":
                if let hidden = value as? Bool {
                    view.isHidden = hidden
                }
            case "style":
                if let style = value as? String {
                    view.mp_applyStyle(style)
                }
            case "class":
                if let className = value as? String,
                   let context = view.mp_pageContext {
                    view.mp_applyClassName(className, context: context)
                }
            default:
                break
            }
        }
    }
    
    private func createView(from node: VNode) -> UIView {
        let mapper = ComponentMapperManager.shared.get(node.tag)
        let context = AppContext.shared.currentPage ?? PageContext(pagePath: "")
        return mapper?.mapToView(node, context: context) ?? UIView()
    }
}

import UIKit

// MARK: - UIView PageContext Extension

private var pageContextKey: UInt8 = 0

extension UIView {
    var mp_pageContext: PageContext? {
        get {
            return objc_getAssociatedObject(self, &pageContextKey) as? PageContext
        }
        set {
            objc_setAssociatedObject(self, &pageContextKey, newValue, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        }
    }
}
