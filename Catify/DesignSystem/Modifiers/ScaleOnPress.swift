import SwiftUI

// MARK: - Scale Button Style

struct ScaleButtonStyle: ButtonStyle {
    var scale: CGFloat = 0.95
    
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? scale : 1)
            .animation(.spring(response: 0.2, dampingFraction: 0.6), value: configuration.isPressed)
    }
}

// MARK: - Primary Button Style

struct PrimaryButtonStyle: ButtonStyle {
    var isDisabled: Bool = false
    
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.appSubtitle(18))
            .foregroundStyle(.white)
            .padding(.vertical, 18)
            .frame(maxWidth: .infinity)
            .background(
                isDisabled ? Color.gray : Color.appPrimary
            )
            .clipShape(RoundedRectangle(cornerRadius: CornerRadius.xxl))
            .shadow(
                color: isDisabled ? .clear : Color.appPrimary.opacity(0.4),
                radius: 16,
                y: 8
            )
            .opacity(configuration.isPressed ? 0.9 : 1)
            .scaleEffect(configuration.isPressed ? 0.98 : 1)
            .animation(.spring(response: 0.2), value: configuration.isPressed)
    }
}

// MARK: - Secondary Button Style

struct SecondaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.appSubtitle(16))
            .foregroundStyle(Color.appPrimary)
            .padding(.vertical, 14)
            .padding(.horizontal, 24)
            .background(Color.appPrimary.opacity(0.1))
            .clipShape(Capsule())
            .opacity(configuration.isPressed ? 0.8 : 1)
            .scaleEffect(configuration.isPressed ? 0.98 : 1)
            .animation(.spring(response: 0.2), value: configuration.isPressed)
    }
}

// MARK: - Icon Button Style

struct IconButtonStyle: ButtonStyle {
    var size: CGFloat = 48
    var backgroundColor: Color = .appSurface
    
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .frame(width: size, height: size)
            .background(backgroundColor)
            .clipShape(Circle())
            .opacity(configuration.isPressed ? 0.8 : 1)
            .scaleEffect(configuration.isPressed ? 0.95 : 1)
            .animation(.spring(response: 0.2), value: configuration.isPressed)
    }
}

// MARK: - View Extensions

extension View {
    func scaleOnPress(scale: CGFloat = 0.95) -> some View {
        self.buttonStyle(ScaleButtonStyle(scale: scale))
    }
}

// MARK: - Jiggle Modifier

struct JiggleModifier: ViewModifier {
    let isEnabled: Bool
    @State private var rotation: Double = 0
    
    func body(content: Content) -> some View {
        content
            .rotationEffect(.degrees(isEnabled ? rotation : 0))
            .onAppear {
                if isEnabled {
                    startJiggle()
                }
            }
            .onChange(of: isEnabled) { _, newValue in
                if newValue {
                    startJiggle()
                } else {
                    withAnimation(.easeOut(duration: 0.1)) {
                        rotation = 0
                    }
                }
            }
    }
    
    private func startJiggle() {
        let baseAnimation = Animation.easeInOut(duration: 0.1)
        let repeated = baseAnimation.repeatForever(autoreverses: true)
        
        rotation = -0.5
        
        withAnimation(repeated) {
            rotation = 0.5
        }
    }
}

extension View {
    func jiggle(when isEnabled: Bool) -> some View {
        modifier(JiggleModifier(isEnabled: isEnabled))
    }
}
