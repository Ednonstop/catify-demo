import SwiftUI
import ComposableArchitecture

// MARK: - App View (Root with Tab Bar)

struct AppView: View {
    @Bindable var store: StoreOf<AppFeature>
    
    var body: some View {
        TabView(selection: $store.selectedTab.sending(\.tabSelected)) {
            // Translator Tab
            TranslatorView(
                store: store.scope(state: \.translator, action: \.translator)
            )
            .tabItem {
                Label(AppFeature.State.Tab.translator.title, systemImage: AppFeature.State.Tab.translator.icon)
            }
            .tag(AppFeature.State.Tab.translator)
            
            // Soundboard Tab
            SoundboardView(
                store: store.scope(state: \.soundboard, action: \.soundboard)
            )
            .tabItem {
                Label(AppFeature.State.Tab.soundboard.title, systemImage: AppFeature.State.Tab.soundboard.icon)
            }
            .tag(AppFeature.State.Tab.soundboard)
        }
        .tint(Color.appPrimary)
    }
}

// MARK: - Preview

#Preview {
    AppView(
        store: Store(initialState: AppFeature.State()) {
            AppFeature()
        }
    )
}
