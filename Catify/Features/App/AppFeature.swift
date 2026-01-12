import ComposableArchitecture
import Foundation

// MARK: - App Feature (Root)

/// Root TCA Feature managing app-level navigation
@Reducer
struct AppFeature {
    
    // MARK: - State
    
    @ObservableState
    struct State: Equatable {
        /// Currently selected tab
        var selectedTab: Tab = .translator
        
        /// Translator feature state
        var translator = TranslatorFeature.State()
        
        /// Soundboard feature state
        var soundboard = SoundboardFeature.State()
        
        /// Available tabs
        enum Tab: String, CaseIterable, Identifiable, Sendable {
            case translator
            case soundboard
            
            var id: String { rawValue }
            
            var title: String {
                switch self {
                case .translator: return "Translator"
                case .soundboard: return "Soundboard"
                }
            }
            
            var icon: String {
                switch self {
                case .translator: return "waveform.and.mic"
                case .soundboard: return "music.note.list"
                }
            }
        }
    }
    
    // MARK: - Actions
    
    @CasePathable
    enum Action: Sendable {
        /// Tab changed
        case tabSelected(State.Tab)
        
        /// Translator actions
        case translator(TranslatorFeature.Action)
        
        /// Soundboard actions
        case soundboard(SoundboardFeature.Action)
    }
    
    // MARK: - Reducer Body
    
    var body: some ReducerOf<Self> {
        Scope(state: \.translator, action: \.translator) {
            TranslatorFeature()
        }
        
        Scope(state: \.soundboard, action: \.soundboard) {
            SoundboardFeature()
        }
        
        Reduce { state, action in
            switch action {
            case let .tabSelected(tab):
                state.selectedTab = tab
                return .none
                
            case .translator, .soundboard:
                return .none
            }
        }
    }
}
