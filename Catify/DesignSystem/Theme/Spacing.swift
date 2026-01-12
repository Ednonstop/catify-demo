import SwiftUI

// MARK: - Spacing System

/// Design system spacing constants
enum Spacing {
    /// Extra extra small spacing: 4pt
    static let xxs: CGFloat = 4
    
    /// Extra small spacing: 4pt
    static let xs: CGFloat = 4
    
    /// Small spacing: 8pt
    static let sm: CGFloat = 8
    
    /// Medium spacing: 16pt
    static let md: CGFloat = 16
    
    /// Medium-large spacing: 20pt
    static let ml: CGFloat = 20
    
    /// Large spacing: 24pt
    static let lg: CGFloat = 24
    
    /// Extra large spacing: 32pt
    static let xl: CGFloat = 32
    
    /// Double extra large spacing: 48pt
    static let xxl: CGFloat = 48
    
    /// Huge spacing: 48pt
    static let huge: CGFloat = 48
    
    /// Massive spacing: 64pt
    static let massive: CGFloat = 64
}

// MARK: - Icon Sizes

enum IconSize {
    static let tiny: CGFloat = 12
    static let small: CGFloat = 16
    static let medium: CGFloat = 20
    static let regular: CGFloat = 24
    static let large: CGFloat = 28
    static let xl: CGFloat = 32
    static let huge: CGFloat = 40
    static let hero: CGFloat = 48
    static let featured: CGFloat = 64
}

// MARK: - Animation Durations

enum AnimationDuration {
    static let quick: Double = 0.15
    static let fast: Double = 0.2
    static let standard: Double = 0.3
    static let slow: Double = 0.4
    static let verySlow: Double = 0.5
}

// MARK: - View Extensions for Spacing

extension View {
    func horizontalPadding(_ spacing: CGFloat = Spacing.md) -> some View {
        self.padding(.horizontal, spacing)
    }
    
    func verticalPadding(_ spacing: CGFloat = Spacing.md) -> some View {
        self.padding(.vertical, spacing)
    }
    
    func screenPadding() -> some View {
        self.padding(.horizontal, Spacing.md)
    }
    
    func shadowSmall() -> some View {
        shadow(color: .black.opacity(0.05), radius: 4, y: 2)
    }
    
    func shadowMedium() -> some View {
        shadow(color: .black.opacity(0.08), radius: 8, y: 4)
    }
    
    func shadowLarge() -> some View {
        shadow(color: .black.opacity(0.1), radius: 16, y: 8)
    }
    
    func shadowPrimary() -> some View {
        shadow(color: Color.appPrimary.opacity(0.3), radius: 12, y: 6)
    }
}
