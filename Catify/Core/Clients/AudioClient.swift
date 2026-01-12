import AVFoundation
import ComposableArchitecture

// MARK: - Audio Client Interface

/// TCA Dependency for audio recording and playback
struct AudioClient {
    /// Start recording audio, returns a stream of audio levels (0.0 - 1.0)
    var startRecording: @Sendable () async throws -> AsyncStream<Float>
    
    /// Stop recording and return the file URL
    var stopRecording: @Sendable () async throws -> URL
    
    /// Play audio file at URL
    var play: @Sendable (URL) async throws -> Void
    
    /// Play audio file at URL (alias for play)
    var playAudioFile: @Sendable (URL) async throws -> Void
    
    /// Play audio file from app bundle by filename
    var playBundleSound: @Sendable (String) async throws -> Void
    
    /// Stop current playback
    var stopPlayback: @Sendable () async -> Void
    
    /// Request microphone permission
    var requestPermission: @Sendable () async -> Bool
    
    /// Check if recording is in progress
    var isRecording: @Sendable () -> Bool
}

// MARK: - Audio Error

enum AudioError: Error, LocalizedError {
    case noRecordingURL
    case permissionDenied
    case recordingFailed
    case playbackFailed
    
    var errorDescription: String? {
        switch self {
        case .noRecordingURL: return "No recording URL available"
        case .permissionDenied: return "Microphone permission denied"
        case .recordingFailed: return "Recording failed"
        case .playbackFailed: return "Playback failed"
        }
    }
}

// MARK: - Live Implementation

extension AudioClient: DependencyKey {
    static let liveValue: AudioClient = {
        let audioManager = AudioManager()
        
        return AudioClient(
            startRecording: { try await audioManager.startRecording() },
            stopRecording: { try await audioManager.stopRecording() },
            play: { url in try await audioManager.play(url: url) },
            playAudioFile: { url in try await audioManager.play(url: url) },
            playBundleSound: { fileName in try await audioManager.playBundleSound(fileName: fileName) },
            stopPlayback: { await audioManager.stopPlayback() },
            requestPermission: { await audioManager.requestPermission() },
            isRecording: { audioManager.isRecording }
        )
    }()
    
    static let testValue = AudioClient(
        startRecording: { AsyncStream { _ in } },
        stopRecording: { URL(fileURLWithPath: "/tmp/test.m4a") },
        play: { _ in },
        playAudioFile: { _ in },
        playBundleSound: { _ in },
        stopPlayback: { },
        requestPermission: { true },
        isRecording: { false }
    )
    
    static let previewValue = AudioClient(
        startRecording: {
            AsyncStream { continuation in
                Task {
                    for _ in 0..<60 {
                        try? await Task.sleep(for: .milliseconds(50))
                        continuation.yield(Float.random(in: 0.2...0.9))
                    }
                    continuation.finish()
                }
            }
        },
        stopRecording: { URL(fileURLWithPath: "/tmp/preview.m4a") },
        play: { _ in try await Task.sleep(for: .seconds(2)) },
        playAudioFile: { _ in try await Task.sleep(for: .seconds(2)) },
        playBundleSound: { _ in try await Task.sleep(for: .seconds(2)) },
        stopPlayback: { },
        requestPermission: { true },
        isRecording: { false }
    )
}

// MARK: - Dependency Values Extension

extension DependencyValues {
    var audioClient: AudioClient {
        get { self[AudioClient.self] }
        set { self[AudioClient.self] = newValue }
    }
}

// MARK: - Audio Manager (Actor)

/// Thread-safe audio manager using AVFoundation
private actor AudioManager {
    private var audioRecorder: AVAudioRecorder?
    private var audioPlayer: AVAudioPlayer?
    private var recordingURL: URL?
    private var _isRecording = false
    private var levelContinuation: AsyncStream<Float>.Continuation?
    private var levelTask: Task<Void, Never>?
    
    nonisolated var isRecording: Bool {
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
    
    // MARK: - Recording
    
    func startRecording() throws -> AsyncStream<Float> {
        let session = AVAudioSession.sharedInstance()
        try session.setCategory(.playAndRecord, mode: .default, options: [.defaultToSpeaker])
        try session.setActive(true)
        
        let documentsPath = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        let fileName = "recording_\(UUID().uuidString).m4a"
        let fileURL = documentsPath.appendingPathComponent(fileName)
        
        let settings: [String: Any] = [
            AVFormatIDKey: Int(kAudioFormatMPEG4AAC),
            AVSampleRateKey: 44100,
            AVNumberOfChannelsKey: 1,
            AVEncoderAudioQualityKey: AVAudioQuality.high.rawValue
        ]
        
        audioRecorder = try AVAudioRecorder(url: fileURL, settings: settings)
        audioRecorder?.isMeteringEnabled = true
        audioRecorder?.record()
        recordingURL = fileURL
        _isRecording = true
        
        let (stream, continuation) = AsyncStream.makeStream(of: Float.self)
        self.levelContinuation = continuation
        
        levelTask = Task {
            while _isRecording {
                try? await Task.sleep(for: .milliseconds(50))
                updateMetering()
            }
        }
        
        return stream
    }
    
    private func updateMetering() {
        audioRecorder?.updateMeters()
        
        if let recorder = audioRecorder {
            let power = recorder.averagePower(forChannel: 0)
            let normalizedValue = max(0, min(1, (power + 60) / 60))
            levelContinuation?.yield(normalizedValue)
        }
    }
    
    func stopRecording() throws -> URL {
        audioRecorder?.stop()
        _isRecording = false
        levelTask?.cancel()
        levelContinuation?.finish()
        levelContinuation = nil
        
        guard let url = recordingURL else {
            throw AudioError.noRecordingURL
        }
        
        return url
    }
    
    // MARK: - Playback
    
    func play(url: URL) async throws {
        let session = AVAudioSession.sharedInstance()
        try session.setCategory(.playback, mode: .default, options: [.duckOthers])
        try session.setActive(true)
        
        audioPlayer = try AVAudioPlayer(contentsOf: url)
        guard let player = audioPlayer else {
            throw AudioError.playbackFailed
        }
        
        player.prepareToPlay()
        player.volume = 1.0
        
        let success = player.play()
        if !success {
            throw AudioError.playbackFailed
        }
        
        try await Task.sleep(for: .seconds(player.duration + 0.1))
    }
    
    func playBundleSound(fileName: String) async throws {
        let session = AVAudioSession.sharedInstance()
        try session.setCategory(.playback, mode: .default, options: [.duckOthers])
        try session.setActive(true)
        
        let nameWithoutExtension = (fileName as NSString).deletingPathExtension
        let fileExtension = (fileName as NSString).pathExtension
        
        guard let url = Bundle.main.url(forResource: nameWithoutExtension, withExtension: fileExtension) else {
            throw AudioError.playbackFailed
        }
        
        audioPlayer = try AVAudioPlayer(contentsOf: url)
        guard let player = audioPlayer else {
            throw AudioError.playbackFailed
        }
        
        player.prepareToPlay()
        player.volume = 1.0
        
        let success = player.play()
        if !success {
            throw AudioError.playbackFailed
        }
        
        try await Task.sleep(for: .seconds(player.duration + 0.1))
    }
    
    func stopPlayback() {
        audioPlayer?.stop()
        audioPlayer = nil
    }
}
