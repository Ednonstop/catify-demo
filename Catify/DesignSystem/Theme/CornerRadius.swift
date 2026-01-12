import SwiftUI

// MARK: - Corner Radius System

/// Design system corner radius constants
enum CornerRadius {
    static let small: CGFloat = 8
    static let medium: CGFloat = 12
    static let large: CGFloat = 16
    static let lg: CGFloat = 16  // Alias for large
    static let xl: CGFloat = 20
    static let xxl: CGFloat = 24
    static let xxxl: CGFloat = 28
    static let full: CGFloat = 9999
}

// MARK: - RoundedRectangle Extensions

extension RoundedRectangle {
    static func small() -> RoundedRectangle {
        RoundedRectangle(cornerRadius: CornerRadius.small)
    }
    
    static func medium() -> RoundedRectangle {
        RoundedRectangle(cornerRadius: CornerRadius.medium)
    }
    
    static func large() -> RoundedRectangle {
        RoundedRectangle(cornerRadius: CornerRadius.large)
    }
    
    static func xl() -> RoundedRectangle {
        RoundedRectangle(cornerRadius: CornerRadius.xl)
    }
    
    static func xxl() -> RoundedRectangle {
        RoundedRectangle(cornerRadius: CornerRadius.xxl)
    }
    
    static func xxxl() -> RoundedRectangle {
        RoundedRectangle(cornerRadius: CornerRadius.xxxl)
    }
}
