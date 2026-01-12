import SwiftUI
import UIKit

// MARK: - App Font Extension (SF Rounded Design)

extension Font {
    
    // MARK: - Headline (Onboarding)
    
    /// For huge headlines (Onboarding) - 36pt Heavy Rounded
    static func appHeadline() -> Font {
        .system(size: 36, weight: .heavy, design: .rounded)
    }
    
    // MARK: - Title (Screen Headers)
    
    /// For main screen titles (Navigation, Status) - 24-28pt Bold Rounded
    static func appTitle(_ size: CGFloat = 24) -> Font {
        .system(size: size, weight: .bold, design: .rounded)
    }
    
    /// Title 2 style - 22pt Bold Rounded
    static var appTitle2: Font {
        .system(size: 22, weight: .bold, design: .rounded)
    }
    
    /// Title 3 style - 20pt Bold Rounded
    static var appTitle3: Font {
        .system(size: 20, weight: .bold, design: .rounded)
    }
    
    // MARK: - Section Title (Cards, Sheets)
    
    /// For section titles (CorrectionSheet Title) - 20pt Bold Rounded
    static func appSectionTitle() -> Font {
        .system(size: 20, weight: .bold, design: .rounded)
    }
    
    // MARK: - Subtitle (Important Labels)
    
    /// For important labels (Cat Name, Buttons) - 16-18pt Semibold Rounded
    static func appSubtitle(_ size: CGFloat = 16) -> Font {
        .system(size: size, weight: .semibold, design: .rounded)
    }
    
    // MARK: - Body (Main Text)
    
    /// Body text (Hint, Body) - 14-15pt Medium Rounded
    static func appBody(_ size: CGFloat = 14) -> Font {
        .system(size: size, weight: .medium, design: .rounded)
    }
    
    // MARK: - Caption (Small Labels)
    
    /// Small labels (Labels, TabBar) - 11-13pt with customizable weight
    static func appCaption(_ size: CGFloat = 12, weight: Font.Weight = .medium) -> Font {
        .system(size: size, weight: weight, design: .rounded)
    }
}

// MARK: - UIFont Extension (Rounded Design for UIKit)

extension UIFont {
    
    /// Returns SF Rounded font with specified size and weight.
    static func appRounded(size: CGFloat, weight: UIFont.Weight) -> UIFont {
        let systemFont = UIFont.systemFont(ofSize: size, weight: weight)
        
        if let descriptor = systemFont.fontDescriptor.withDesign(.rounded) {
            return UIFont(descriptor: descriptor, size: size)
        }
        
        return systemFont
    }
}
