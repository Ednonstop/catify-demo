import SwiftUI
import ComposableArchitecture

// MARK: - Catify Demo App

/// Demo app showcasing TCA architecture, SwiftUI, and CoreML integration
/// This is a simplified version for portfolio demonstration
@main
struct CatifyApp: App {
    var body: some Scene {
        WindowGroup {
            AppView(
                store: Store(initialState: AppFeature.State()) {
                    AppFeature()
                }
            )
        }
    }
}
