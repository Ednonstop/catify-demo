import SwiftUI
import UIKit

// MARK: - UIColor Extension for Dynamic Colors

extension UIColor {
    convenience init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: // ARGB (32-bit)
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (255, 0, 0, 0)
        }
        
        self.init(
            red: CGFloat(r) / 255,
            green: CGFloat(g) / 255,
            blue: CGFloat(b) / 255,
            alpha: CGFloat(a) / 255
        )
    }
}

// MARK: - App Colors Extension

extension Color {
    
    /// Initialize with light and dark mode hex strings
    init(light: String, dark: String) {
        self.init(uiColor: UIColor { traitCollection in
            return traitCollection.userInterfaceStyle == .dark ? UIColor(hex: dark) : UIColor(hex: light)
        })
    }

    // MARK: - Primary (Brand)
    
    /// Main brand color - Orange
    static let appPrimary = Color(hex: "FF5F2D")
    
    /// Secondary brand color - Pink (for gradients)
    static let appSecondary = Color(hex: "FF4B6A")
    
    /// Primary color light variant
    static let appPrimaryLight = Color(light: "FFE5DC", dark: "3A150A")
    
    /// Primary color dark variant
    static let appPrimaryDark = Color(hex: "E54D1C")
    
    // MARK: - Cat Mode Colors (Cat → Human)
    
    /// Indigo for Cat → Human mode
    static let appIndigo = Color(light: "6366f1", dark: "818cf8")
    
    /// Purple for Cat → Human mode gradient
    static let appPurple = Color(light: "9333ea", dark: "a855f7")
    
    // MARK: - Background
    
    /// Main app background gradient - Warm cream to slightly darker / Soft Black to darker
    static var appBackgroundGradient: LinearGradient {
        LinearGradient(
            colors: [
                Color(light: "FBF7F0", dark: "141414"),
                Color(light: "F0EAE0", dark: "0A0A0A")
            ],
            startPoint: .top,
            endPoint: .bottom
        )
    }
    
    /// Main app background - Warm cream / Soft Black (legacy solid color)
    static let appBackground = Color(light: "FBF7F0", dark: "141414")
    
    /// Modal background - iOS System Gray 6 / Dark Gray
    static let appModalBackground = Color(light: "F2F2F7", dark: "121212")
    
    /// Surface color
    static let appSurface = Color(light: "F8F8F8", dark: "1C1C1E")
    
    /// Card background - Pure white / Dark Gray
    static let appCardBackground = Color(light: "FFFFFF", dark: "1C1C1E")
    
    // MARK: - Text (Gray Scale)
    
    /// Primary text color - Gray 900 / White
    static let appText = Color(light: "111827", dark: "FFFFFF")
    
    /// Primary text color (alias)
    static let appTextPrimary = Color(light: "111827", dark: "FFFFFF")
    
    /// Secondary text color - Gray 500 / Gray 400
    static let appTextSecondary = Color(light: "6B7280", dark: "9CA3AF")
    
    /// Tertiary text color - Gray 400 / Gray 500
    static let appTextTertiary = Color(light: "9CA3AF", dark: "6B7280")
    
    // MARK: - Mode-Specific Colors (Translator)
    
    /// Accent color (Human → Cat mode) - Orange/Pink gradient primary
    static let appAccent = appPrimary
    
    /// Cat mode color (Cat → Human) - Indigo/Purple
    static let appCatMode = appIndigo
    
    // MARK: - UI Elements
    
    /// Border color - Gray 100 / Gray 800
    static let appBorder = Color(light: "F3F4F6", dark: "2C2C2E")
    
    /// Input background - Gray 100 / Darker input
    static let appInputBackground = Color(light: "F3F4F6", dark: "2C2C2E")
    
    /// Divider color - Gray 200 / Gray 800
    static let appDivider = Color(light: "E5E7EB", dark: "27272A")
    
    /// Dashed border color - Gray 300 / Gray 700
    static let appDashedBorder = Color(light: "D1D5DB", dark: "374151")
    
    /// Sound tag background - Gray 100 / Dark Gray
    static let appSoundTagBackground = Color(light: "F3F4F6", dark: "2C2C2E")
    
    /// Segmented control background
    static let appSegmentedControl = Color(light: "767680", dark: "3A3A3C")
    
    // MARK: - Semantic Colors (iOS Standard)
    
    /// Success state - iOS Green
    static let appSuccess = Color(light: "34C759", dark: "32D74B")
    
    /// Destructive/Error state - iOS Red
    static let appDestructive = Color(light: "FF3B30", dark: "FF453A")
    
    /// Error (alias)
    static let appError = Color(light: "FF3B30", dark: "FF453A")
    
    /// Warning state - Orange
    static let appWarning = Color(hex: "FF9800")
    
    /// Info state - Blue
    static let appInfo = Color(hex: "2196F3")
    
    // MARK: - Cat Gradients (Tailwind CSS based)
    
    /// Predefined gradients for cat avatars (matching React: from-X-400 to-Y-500)
    static let catGradients: [[Color]] = [
        [Color(hex: "FB923C"), Color(hex: "EC4899")],  // from-orange-400 to-pink-500
        [Color(hex: "60A5FA"), Color(hex: "06B6D4")],  // from-blue-400 to-cyan-500
        [Color(hex: "A78BFA"), Color(hex: "6366F1")],  // from-purple-400 to-indigo-500
        [Color(hex: "4ADE80"), Color(hex: "10B981")],  // from-green-400 to-emerald-500
        [Color(hex: "F87171"), Color(hex: "F43F5E")],  // from-red-400 to-rose-500
        [Color(hex: "FACC15"), Color(hex: "F97316")],  // from-yellow-400 to-orange-500
        [Color(hex: "2DD4BF"), Color(hex: "10B981")],  // from-teal-400 to-emerald-500
        [Color(hex: "F472B6"), Color(hex: "FB7185")],  // from-pink-400 to-rose-400
    ]
    
    // MARK: - Init from Hex
    
    /// Initialize Color from hex string
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: // ARGB (32-bit)
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (255, 0, 0, 0)
        }
        
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}

// MARK: - Gradient Extensions

extension LinearGradient {
    /// Get a predefined cat gradient by index
    static func catGradient(index: Int) -> LinearGradient {
        let colors = Color.catGradients[index % Color.catGradients.count]
        return LinearGradient(
            colors: colors,
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }
    
    /// Primary gradient for buttons and highlights
    static var primaryGradient: LinearGradient {
        LinearGradient(
            colors: [Color.appPrimary, Color.appSecondary],
            startPoint: .leading,
            endPoint: .trailing
        )
    }
    
    /// Success gradient
    static var successGradient: LinearGradient {
        LinearGradient(
            colors: [Color(hex: "34C759"), Color(hex: "30D158")],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }
}

// MARK: - Cat Gradient Model

struct CatGradient: Identifiable, Equatable, Sendable {
    let id: String
    let colors: [Color]
    
    var gradient: LinearGradient {
        LinearGradient(
            colors: colors,
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }
    
    /// Tailwind CSS gradient names
    static let all: [CatGradient] = [
        CatGradient(id: "orange-pink", colors: [Color(hex: "FB923C"), Color(hex: "EC4899")]),
        CatGradient(id: "blue-cyan", colors: [Color(hex: "60A5FA"), Color(hex: "06B6D4")]),
        CatGradient(id: "purple-indigo", colors: [Color(hex: "A78BFA"), Color(hex: "6366F1")]),
        CatGradient(id: "green-emerald", colors: [Color(hex: "4ADE80"), Color(hex: "10B981")]),
        CatGradient(id: "red-rose", colors: [Color(hex: "F87171"), Color(hex: "F43F5E")]),
        CatGradient(id: "yellow-orange", colors: [Color(hex: "FACC15"), Color(hex: "F97316")]),
        CatGradient(id: "teal-emerald", colors: [Color(hex: "2DD4BF"), Color(hex: "10B981")]),
        CatGradient(id: "pink-rose", colors: [Color(hex: "F472B6"), Color(hex: "FB7185")])
    ]
    
    static func gradient(at index: Int) -> CatGradient {
        all[index % all.count]
    }
}
