import Foundation
import ComposableArchitecture

// MARK: - State

extension TranslatorFeature {
    @ObservableState
    struct State: Equatable {
        // Mode selection
        var mode: TranslationMode = .humanToCat
        
        // Recording state machine
        var recordingState: RecordingState = .idle
        
        // Audio levels for waveform visualization
        var audioLevels: [Float] = []
        
        // Text input (for keyboard mode)
        var textInput: String = ""
        var showKeyboard: Bool = false
        
        // Translation Results (segregated by mode)
        var catToHumanResult: TranslationResult? = nil
        var humanToCatResult: TranslationResult? = nil
        
        /// Current mode's result
        var currentResult: TranslationResult? {
            switch mode {
            case .catToHuman: return catToHumanResult
            case .humanToCat: return humanToCatResult
            }
        }
        
        var isPlayingResult: Bool = false
        
        // Real-time classification (Cat → Human mode)
        var isClassifying: Bool = false
        var currentClassifiedEmotion: DetailedEmotion? = nil
        var catRecordingURL: URL? = nil
        
        // Processing step (for animation)
        var processingStep: Int = 0
        
        // Error handling
        var showError: Bool = false
        var errorMessage: String = ""
        
        // MARK: - Computed Properties
        var isHumanToCat: Bool { mode == .humanToCat }
        var isProcessing: Bool { recordingState == .processing }
        var hasResult: Bool { currentResult != nil }
    }
    
    // MARK: - Recording State
    
    enum RecordingState: Equatable {
        case idle
        case recording
        case processing
    }
}

// MARK: - Translation Result Model

struct TranslationResult: Equatable, Identifiable {
    let id: UUID
    let text: String
    let emotion: CatEmotion
    var isPersonalized: Bool
    let detailedEmotion: DetailedEmotion?
    let confidence: Double
    let audioURL: URL?
    let intensity: Double
    let recognizedText: String?
    
    init(
        id: UUID = UUID(),
        text: String,
        emotion: CatEmotion,
        isPersonalized: Bool = false,
        detailedEmotion: DetailedEmotion? = nil,
        confidence: Double = 0.85,
        audioURL: URL? = nil,
        intensity: Double = 0.5,
        recognizedText: String? = nil
    ) {
        self.id = id
        self.text = text
        self.emotion = emotion
        self.isPersonalized = isPersonalized
        self.detailedEmotion = detailedEmotion
        self.confidence = confidence
        self.audioURL = audioURL
        self.intensity = intensity
        self.recognizedText = recognizedText
    }
}
