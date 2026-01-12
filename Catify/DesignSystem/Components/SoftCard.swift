import SwiftUI

// MARK: - Soft Card Modifier

struct SoftCardModifier: ViewModifier {
    var cornerRadius: CGFloat = CornerRadius.large
    var backgroundColor: Color = .appCardBackground
    var shadowRadius: CGFloat = 8
    var shadowY: CGFloat = 4
    
    func body(content: Content) -> some View {
        content
            .padding(Spacing.md)
            .background(backgroundColor)
            .clipShape(RoundedRectangle(cornerRadius: cornerRadius))
            .shadow(
                color: .black.opacity(0.03),
                radius: shadowRadius,
                y: shadowY
            )
    }
}

// MARK: - View Extension

extension View {
    func softCard(
        cornerRadius: CGFloat = CornerRadius.large,
        backgroundColor: Color = .appCardBackground
    ) -> some View {
        modifier(SoftCardModifier(
            cornerRadius: cornerRadius,
            backgroundColor: backgroundColor
        ))
    }
}

// MARK: - Soft Card View Component

struct SoftCard<Content: View>: View {
    let cornerRadius: CGFloat
    let backgroundColor: Color
    @ViewBuilder let content: () -> Content
    
    init(
        cornerRadius: CGFloat = CornerRadius.large,
        backgroundColor: Color = .appCardBackground,
        @ViewBuilder content: @escaping () -> Content
    ) {
        self.cornerRadius = cornerRadius
        self.backgroundColor = backgroundColor
        self.content = content
    }
    
    var body: some View {
        content()
            .padding(Spacing.md)
            .background(backgroundColor)
            .clipShape(RoundedRectangle(cornerRadius: cornerRadius))
            .shadow(
                color: .black.opacity(0.03),
                radius: 8,
                y: 4
            )
    }
}
