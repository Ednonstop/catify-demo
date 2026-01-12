import UIKit
import Dependencies

// MARK: - Haptics Client

struct HapticsClient: Sendable {
    var impact: @Sendable (UIImpactFeedbackGenerator.FeedbackStyle) async -> Void
    var notification: @Sendable (UINotificationFeedbackGenerator.FeedbackType) async -> Void
    var selection: @Sendable () async -> Void
}

// MARK: - Dependency Key

extension HapticsClient: DependencyKey {
    static let liveValue = HapticsClient(
        impact: { style in
            await MainActor.run {
                UIImpactFeedbackGenerator(style: style).impactOccurred()
            }
        },
        notification: { type in
            await MainActor.run {
                UINotificationFeedbackGenerator().notificationOccurred(type)
            }
        },
        selection: {
            await MainActor.run {
                UISelectionFeedbackGenerator().selectionChanged()
            }
        }
    )
    
    static let previewValue = HapticsClient(
        impact: { _ in },
        notification: { _ in },
        selection: { }
    )
    
    static let testValue = HapticsClient(
        impact: { _ in },
        notification: { _ in },
        selection: { }
    )
}

// MARK: - Dependency Values

extension DependencyValues {
    var haptics: HapticsClient {
        get { self[HapticsClient.self] }
        set { self[HapticsClient.self] = newValue }
    }
}
