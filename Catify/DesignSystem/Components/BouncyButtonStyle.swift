import SwiftUI

// MARK: - Bouncy Button Style

/// A custom button style that provides a tactile "bouncy" feel on press.
public struct BouncyButtonStyle: ButtonStyle {
    
    private let pressedScale: CGFloat
    private let pressedOpacity: CGFloat
    private let springResponse: Double
    private let springDamping: Double
    
    public init(
        pressedScale: CGFloat = 0.95,
        pressedOpacity: CGFloat = 0.9,
        springResponse: Double = 0.3,
        springDamping: Double = 0.6
    ) {
        self.pressedScale = pressedScale
        self.pressedOpacity = pressedOpacity
        self.springResponse = springResponse
        self.springDamping = springDamping
    }
    
    public func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? pressedScale : 1.0)
            .opacity(configuration.isPressed ? pressedOpacity : 1.0)
            .animation(
                .spring(response: springResponse, dampingFraction: springDamping),
                value: configuration.isPressed
            )
    }
}
