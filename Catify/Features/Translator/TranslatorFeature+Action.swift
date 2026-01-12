import Foundation
import ComposableArchitecture

// MARK: - Action

extension TranslatorFeature {
    @CasePathable
    enum Action: BindableAction {
        // Lifecycle
        case onAppear
        
        // Mode selection
        case setMode(TranslationMode)
        
        // Recording
        case microphoneTapped
        case startRecording
        case stopRecording
        case audioLevelUpdated(Float)
        case recordingFinished
        
        // Real-time classification (Cat → Human)
        case startClassifying
        case stopClassifying
        case classificationResult(DetailedEmotion)
        case classificationFailed(String)
        case confirmClassification
        case catRecordingSaved(URL?)
        
        // Processing
        case startProcessing(audioURL: URL?)
        case updateProcessingStep
        case processingFinished(TranslationResult)
        
        // Keyboard mode
        case showKeyboardTapped
        case hideKeyboard
        case textInputChanged(String)
        case translateTextTapped
        
        // Result actions
        case playResultTapped
        case stopPlaying
        case newTranslation
        
        // Error handling
        case dismissError
        
        // Binding
        case binding(BindingAction<State>)
    }
}
