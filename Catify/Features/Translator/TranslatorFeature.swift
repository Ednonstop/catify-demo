import Foundation
import ComposableArchitecture

// MARK: - Translator Feature

/// Demo Translator feature showcasing TCA architecture
/// Simplified for portfolio demonstration
@Reducer
struct TranslatorFeature {
    
    // MARK: - Dependencies
    
    @Dependency(\.continuousClock) var clock
    @Dependency(\.audioClient) var audioClient
    @Dependency(\.audioClassifierClient) var audioClassifierClient
    @Dependency(\.haptics) var haptics
    @Dependency(\.phraseBank) var phraseBank
    
    // MARK: - Reducer
    
    var body: some ReducerOf<Self> {
        BindingReducer()
        
        Reduce { state, action in
            switch action {
            // MARK: - Lifecycle
            case .onAppear:
                return .run { send in
                    try? await phraseBank.loadPhrases()
                }
                
            // MARK: - Mode Selection
            case let .setMode(mode):
                state.mode = mode
                state.showKeyboard = false
                return .run { _ in await haptics.selection() }
                
            // MARK: - Recording Flow
            case .microphoneTapped:
                switch state.recordingState {
                case .idle:
                    if state.mode == .humanToCat {
                        return .send(.startRecording)
                    } else {
                        return .send(.startClassifying)
                    }
                case .recording:
                    return .send(.stopRecording)
                case .processing:
                    return .none
                }
                
            case .startRecording:
                state.recordingState = .recording
                state.audioLevels = []
                
                return .run { send in
                    await haptics.impact(.heavy)
                    
                    let hasPermission = await audioClient.requestPermission()
                    guard hasPermission else {
                        await send(.recordingFinished)
                        return
                    }
                    
                    let stream = try await audioClient.startRecording()
                    for await level in stream {
                        await send(.audioLevelUpdated(level))
                    }
                }
                .cancellable(id: "translator.recording")
                
            case .stopRecording:
                return .merge(
                    .cancel(id: "translator.recording"),
                    .run { send in
                        let url = try await audioClient.stopRecording()
                        await send(.startProcessing(audioURL: url))
                    }
                )
                
            case let .audioLevelUpdated(level):
                state.audioLevels.append(level)
                if state.audioLevels.count > 50 {
                    state.audioLevels.removeFirst()
                }
                return .none
                
            case .recordingFinished:
                state.recordingState = .idle
                return .none
                
            // MARK: - Classification (Cat → Human)
            case .startClassifying:
                state.recordingState = .recording
                state.isClassifying = true
                state.currentClassifiedEmotion = nil
                state.audioLevels = []
                
                return .run { send in
                    await haptics.impact(.heavy)
                    
                    let hasPermission = await audioClassifierClient.requestPermission()
                    guard hasPermission else {
                        await send(.classificationFailed("Microphone permission denied"))
                        return
                    }
                    
                    let stream = try await audioClassifierClient.startListening()
                    for await detailedEmotion in stream {
                        await send(.classificationResult(detailedEmotion))
                    }
                }
                .cancellable(id: "translator.classifying")
                
            case .stopClassifying:
                state.isClassifying = false
                
                return .merge(
                    .cancel(id: "translator.classifying"),
                    .run { send in
                        let url = await audioClassifierClient.stopListening()
                        await send(.catRecordingSaved(url))
                    }
                )
                
            case let .classificationResult(detailedEmotion):
                state.currentClassifiedEmotion = detailedEmotion
                // Auto-generate audio level for visual feedback
                let level = Float.random(in: 0.3...0.9)
                state.audioLevels.append(level)
                if state.audioLevels.count > 50 {
                    state.audioLevels.removeFirst()
                }
                return .none
                
            case let .classificationFailed(message):
                state.isClassifying = false
                state.recordingState = .idle
                state.errorMessage = message
                state.showError = true
                return .run { _ in await haptics.notification(.error) }
                
            case .confirmClassification:
                guard let emotion = state.currentClassifiedEmotion else {
                    return .send(.classificationFailed("No emotion detected"))
                }
                
                state.recordingState = .processing
                
                return .run { [emotion] send in
                    let phrase = try await phraseBank.phraseForEmotion(
                        emotion.catEmotion ?? .happy,
                        3,
                        TimeOfDay.current()
                    )
                    
                    let result = TranslationResult(
                        text: phrase.text,
                        emotion: emotion.catEmotion ?? .happy,
                        detailedEmotion: emotion,
                        confidence: emotion.confidence
                    )
                    
                    await send(.processingFinished(result))
                }
                
            case let .catRecordingSaved(url):
                state.catRecordingURL = url
                
                if state.currentClassifiedEmotion != nil {
                    return .send(.confirmClassification)
                } else {
                    return .send(.classificationFailed("No cat sound detected"))
                }
                
            // MARK: - Processing
            case let .startProcessing(audioURL):
                state.recordingState = .processing
                state.processingStep = 0
                
                return .run { send in
                    // Simulate processing steps
                    for step in 1...3 {
                        try await Task.sleep(for: .milliseconds(500))
                        await send(.updateProcessingStep)
                    }
                    
                    // Demo: Generate random emotion
                    let emotion = CatEmotion.random
                    let result = TranslationResult(
                        text: emotion.catSound,
                        emotion: emotion,
                        confidence: 0.85,
                        intensity: Double.random(in: 0.3...0.9)
                    )
                    
                    await send(.processingFinished(result))
                }
                .cancellable(id: "translator.processing")
                
            case .updateProcessingStep:
                state.processingStep += 1
                return .none
                
            case let .processingFinished(result):
                state.recordingState = .idle
                state.processingStep = 0
                
                switch state.mode {
                case .humanToCat:
                    state.humanToCatResult = result
                case .catToHuman:
                    state.catToHumanResult = result
                }
                
                return .run { _ in await haptics.notification(.success) }
                
            // MARK: - Keyboard Input
            case .showKeyboardTapped:
                state.showKeyboard = true
                return .none
                
            case .hideKeyboard:
                state.showKeyboard = false
                return .none
                
            case let .textInputChanged(text):
                state.textInput = text
                return .none
                
            case .translateTextTapped:
                guard !state.textInput.isEmpty else { return .none }
                
                state.showKeyboard = false
                
                return .run { [text = state.textInput] send in
                    let emotion = CatEmotion.random
                    let result = TranslationResult(
                        text: emotion.catSound,
                        emotion: emotion,
                        confidence: 0.85,
                        recognizedText: text
                    )
                    await send(.processingFinished(result))
                }
                
            // MARK: - Result Actions
            case .playResultTapped:
                state.isPlayingResult = true
                
                return .run { [mode = state.mode, emotion = state.currentResult?.emotion ?? .happy] send in
                    // Demo: Play sound would happen here
                    try await Task.sleep(for: .seconds(2))
                    await send(.stopPlaying)
                }
                .cancellable(id: "translator.playback")
                
            case .stopPlaying:
                state.isPlayingResult = false
                return .cancel(id: "translator.playback")
                
            case .newTranslation:
                switch state.mode {
                case .humanToCat:
                    state.humanToCatResult = nil
                case .catToHuman:
                    state.catToHumanResult = nil
                }
                state.textInput = ""
                state.currentClassifiedEmotion = nil
                state.audioLevels = []
                return .none
                
            // MARK: - Error Handling
            case .dismissError:
                state.showError = false
                state.errorMessage = ""
                return .none
                
            case .binding:
                return .none
            }
        }
    }
}
