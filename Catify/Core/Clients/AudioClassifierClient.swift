import AVFoundation
import SoundAnalysis
import CoreML
import ComposableArchitecture

// MARK: - Audio Classifier Client Interface

/// TCA Dependency for real-time cat sound classification
struct AudioClassifierClient {
    /// Start listening and classifying cat sounds
    /// Returns a stream of detailed emotions (12 refined states from 4 base ML classes)
    var startListening: @Sendable () async throws -> AsyncStream<DetailedEmotion>
    
    /// Stop listening and return the recorded audio URL (if recording was enabled)
    var stopListening: @Sendable () async -> URL?
    
    /// Request microphone permission
    var requestPermission: @Sendable () async -> Bool
    
    /// Check if currently listening
    var isListening: @Sendable () -> Bool
}

// MARK: - Audio Classifier Error

enum AudioClassifierError: Error, LocalizedError {
    case modelNotFound
    case invalidAudioFormat
    case classificationFailed
    
    var errorDescription: String? {
        switch self {
        case .modelNotFound: return "Cat sound classifier model not found"
        case .invalidAudioFormat: return "Invalid audio format"
        case .classificationFailed: return "Classification failed"
        }
    }
}

// MARK: - Dependency Key

extension AudioClassifierClient: DependencyKey {
    static let liveValue: AudioClassifierClient = {
        let manager = AudioClassifierManager()
        
        return AudioClassifierClient(
            startListening: { try await manager.startListening() },
            stopListening: { await manager.stopListening() },
            requestPermission: { await manager.requestPermission() },
            isListening: { manager.isListening }
        )
    }()
    
    static let testValue = AudioClassifierClient(
        startListening: {
            AsyncStream { continuation in
                Task {
                    for _ in ["Happy", "Hungry", "Playful"] {
                        try? await Task.sleep(for: .seconds(2))
                        continuation.yield(DetailedEmotion.relaxed())
                    }
                    continuation.finish()
                }
            }
        },
        stopListening: { nil },
        requestPermission: { true },
        isListening: { false }
    )
    
    static let previewValue = testValue
}

// MARK: - Dependency Values Extension

extension DependencyValues {
    var audioClassifierClient: AudioClassifierClient {
        get { self[AudioClassifierClient.self] }
        set { self[AudioClassifierClient.self] = newValue }
    }
}

// MARK: - Audio Classifier Manager (Actor)

/// Thread-safe manager for Core ML sound classification with heuristic post-processing
private actor AudioClassifierManager {
    private var audioEngine: AVAudioEngine?
    private var soundClassifier: SNClassifySoundRequest?
    private var streamAnalyzer: SNAudioStreamAnalyzer?
    private var resultsObserver: ClassificationResultsObserver?
    private var continuation: AsyncStream<DetailedEmotion>.Continuation?
    private var _isListening = false
    
    /// Emotion refiner for heuristic post-processing
    private let emotionRefiner = EmotionRefiner()
    
    /// Audio file writer for recording during classification
    private var audioFile: AVAudioFile?
    
    /// URL of the recording file
    private var recordingURL: URL?
    
    nonisolated var isListening: Bool {
        false
    }
    
    // MARK: - Permission
    
    func requestPermission() async -> Bool {
        await withCheckedContinuation { continuation in
            AVAudioApplication.requestRecordPermission { granted in
                continuation.resume(returning: granted)
            }
        }
    }
    
    // MARK: - Start Listening
    
    func startListening() throws -> AsyncStream<DetailedEmotion> {
        _ = stopListeningSync()
        emotionRefiner.reset()
        
        let session = AVAudioSession.sharedInstance()
        try session.setCategory(.playAndRecord, mode: .measurement, options: [.defaultToSpeaker, .allowBluetoothHFP])
        try session.setActive(true)
        
        let engine = AVAudioEngine()
        let inputNode = engine.inputNode
        let inputFormat = inputNode.outputFormat(forBus: 0)
        
        guard inputFormat.sampleRate > 0 && inputFormat.channelCount > 0 else {
            throw AudioClassifierError.invalidAudioFormat
        }
        
        // Setup recording file
        let documentsPath = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        let cafFileName = "cat_classification_\(UUID().uuidString).caf"
        let cafURL = documentsPath.appendingPathComponent(cafFileName)
        self.recordingURL = cafURL
        
        let pcmSettings: [String: Any] = [
            AVFormatIDKey: Int(kAudioFormatLinearPCM),
            AVSampleRateKey: inputFormat.sampleRate,
            AVNumberOfChannelsKey: inputFormat.channelCount,
            AVLinearPCMBitDepthKey: 32,
            AVLinearPCMIsFloatKey: true,
            AVLinearPCMIsBigEndianKey: false,
            AVLinearPCMIsNonInterleaved: inputFormat.isInterleaved ? false : true
        ]
        
        do {
            self.audioFile = try AVAudioFile(forWriting: cafURL, settings: pcmSettings, commonFormat: inputFormat.commonFormat, interleaved: inputFormat.isInterleaved)
        } catch {
            self.audioFile = nil
            self.recordingURL = nil
        }
        
        let analyzer = SNAudioStreamAnalyzer(format: inputFormat)
        let classifyRequest = try createClassificationRequest()
        let smoother = PredictionSmoother(bufferSize: 8, threshold: 0.65)
        
        let (stream, cont) = AsyncStream.makeStream(of: DetailedEmotion.self)
        self.continuation = cont
        
        let refiner = self.emotionRefiner
        
        let observer = ClassificationResultsObserver(
            smoother: smoother,
            onResult: { label, confidence in
                let audioLevel = Float(confidence)
                let detailedEmotion = refiner.refine(baseEmotion: label, audioLevel: audioLevel)
                cont.yield(detailedEmotion)
            }
        )
        
        try analyzer.add(classifyRequest, withObserver: observer)
        
        let audioFileRef = self.audioFile
        
        inputNode.installTap(onBus: 0, bufferSize: 8192, format: inputFormat) { buffer, time in
            if let file = audioFileRef {
                try? file.write(from: buffer)
            }
            analyzer.analyze(buffer, atAudioFramePosition: time.sampleTime)
        }
        
        engine.prepare()
        try engine.start()
        
        self.audioEngine = engine
        self.soundClassifier = classifyRequest
        self.streamAnalyzer = analyzer
        self.resultsObserver = observer
        self._isListening = true
        
        return stream
    }
    
    // MARK: - Stop Listening
    
    func stopListening() -> URL? {
        stopListeningSync()
    }
    
    private func stopListeningSync() -> URL? {
        audioEngine?.inputNode.removeTap(onBus: 0)
        audioEngine?.stop()
        audioEngine = nil
        
        streamAnalyzer = nil
        soundClassifier = nil
        resultsObserver = nil
        
        continuation?.finish()
        continuation = nil
        
        _isListening = false
        
        let savedURL = recordingURL
        audioFile = nil
        recordingURL = nil
        
        try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
        
        if let url = savedURL {
            if FileManager.default.fileExists(atPath: url.path) {
                do {
                    let attributes = try FileManager.default.attributesOfItem(atPath: url.path)
                    let fileSize = attributes[.size] as? Int64 ?? 0
                    if fileSize > 0 {
                        return url
                    }
                } catch {
                    // File exists but couldn't get attributes
                }
            }
        }
        
        return nil
    }
    
    // MARK: - Create Classification Request
    
    private func createClassificationRequest() throws -> SNClassifySoundRequest {
        // Try compiled model first
        if let appleModelURL = Bundle.main.url(forResource: "CatSoundClassifierApple", withExtension: "mlmodelc") {
            let compiledModel = try MLModel(contentsOf: appleModelURL)
            return try SNClassifySoundRequest(mlModel: compiledModel)
        }
        
        // Try to compile from mlmodel
        if let appleSourceURL = Bundle.main.url(forResource: "CatSoundClassifierApple", withExtension: "mlmodel") {
            let compiledURL = try MLModel.compileModel(at: appleSourceURL)
            let compiledModel = try MLModel(contentsOf: compiledURL)
            return try SNClassifySoundRequest(mlModel: compiledModel)
        }
        
        throw AudioClassifierError.modelNotFound
    }
}

// MARK: - Classification Results Observer

private final class ClassificationResultsObserver: NSObject, SNResultsObserving, @unchecked Sendable {
    private let smoother: PredictionSmoother
    private let onResult: @Sendable (String, Double) -> Void
    
    nonisolated init(smoother: PredictionSmoother, onResult: @escaping @Sendable (String, Double) -> Void) {
        self.smoother = smoother
        self.onResult = onResult
    }
    
    nonisolated func request(_ request: SNRequest, didProduce result: SNResult) {
        guard let classification = result as? SNClassificationResult else { return }
        guard let topResult = classification.classifications.first else { return }
        
        let mappedLabel = mapLabelToEmotion(topResult.identifier)
        
        if let smoothedLabel = smoother.addPrediction(mappedLabel) {
            onResult(smoothedLabel, topResult.confidence)
        }
    }
    
    nonisolated func request(_ request: SNRequest, didFailWithError error: Error) {
        print("Classification error: \(error.localizedDescription)")
    }
    
    nonisolated func requestDidComplete(_ request: SNRequest) {
        print("Classification request completed")
    }
    
    // MARK: - Label Mapping
    
    /// Maps ML model labels to 4 base emotions for EmotionRefiner
    private nonisolated func mapLabelToEmotion(_ modelLabel: String) -> String {
        let label = modelLabel.lowercased()
        
        // Happy indicators
        if label.contains("happy") || label.contains("content") || label.contains("chirp") || label.contains("trill") {
            return "Happy"
        }
        
        // Hungry indicators
        if label.contains("hungry") || label.contains("meow") || label.contains("demand") || label.contains("food") {
            return "Hungry"
        }
        
        // Angry indicators
        if label.contains("angry") || label.contains("hiss") || label.contains("growl") || label.contains("aggressive") {
            return "Angry"
        }
        
        // Purr (special case)
        if label.contains("purr") {
            return "Purr"
        }
        
        // Lonely/other
        if label.contains("lonely") || label.contains("cry") || label.contains("yowl") || label.contains("call") {
            return "Lonely"
        }
        
        // Default mapping
        return "Happy"
    }
}
