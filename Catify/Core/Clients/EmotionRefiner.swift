import Foundation

// MARK: - Emotion Refiner

/// Maps 4 base ML classes into 12 detailed emotional states
/// Uses audio properties (loudness via confidence, repetition) for refinement
final class EmotionRefiner: @unchecked Sendable {
    
    // MARK: - Configuration
    
    private let loudnessThreshold: Float = 0.85
    private let repetitionWindow: TimeInterval = 3.0
    private let longDurationThreshold: TimeInterval = 1.5
    private let veryLongDurationThreshold: TimeInterval = 3.0
    private let maxAudioLevelHistory: Int = 10
    
    // MARK: - State (Thread-safe via lock)
    
    private let lock = NSLock()
    private nonisolated(unsafe) var emotionHistory: [(emotion: String, timestamp: Date)] = []
    private nonisolated(unsafe) var audioLevelHistory: [Float] = []
    private nonisolated(unsafe) var soundStartTime: Date?
    private nonisolated(unsafe) var lastSoundTime: Date?
    
    // MARK: - Init
    
    nonisolated init() {}
    
    // MARK: - Public Methods
    
    /// Update audio level history
    nonisolated func updateAudioLevel(_ level: Float) {
        lock.lock()
        defer { lock.unlock() }
        
        audioLevelHistory.append(level)
        if audioLevelHistory.count > maxAudioLevelHistory {
            audioLevelHistory.removeFirst()
        }
    }
    
    /// Refine a base emotion into a detailed emotion
    nonisolated func refine(baseEmotion: String, audioLevel: Float) -> DetailedEmotion {
        lock.lock()
        defer { lock.unlock() }
        
        let now = Date()
        
        updateSoundTiming(now: now)
        
        if audioLevel > 0 {
            updateAudioLevelHistory(level: audioLevel)
        }
        
        let effectiveLevel = audioLevel > 0 ? audioLevel : getSmoothedAudioLevel()
        let isLoud = effectiveLevel > loudnessThreshold
        let duration = getSoundDuration()
        let repetitionCount = getRepetitionCount(for: baseEmotion, within: repetitionWindow)
        
        addToHistory(emotion: baseEmotion, at: now)
        
        let detailedEmotion: DetailedEmotion
        
        switch baseEmotion.lowercased() {
        case "happy":
            detailedEmotion = refineHappy(isLoud: isLoud, duration: duration, repetitionCount: repetitionCount)
        case "hungry":
            detailedEmotion = refineHungry(isLoud: isLoud, duration: duration, repetitionCount: repetitionCount)
        case "angry":
            detailedEmotion = refineAngry(isLoud: isLoud, duration: duration)
        case "lonely":
            detailedEmotion = refineLonely(isLoud: isLoud, duration: duration)
        case "purr":
            detailedEmotion = .purring(confidence: Double(audioLevel))
        default:
            detailedEmotion = DetailedEmotion(
                title: baseEmotion.capitalized,
                subtitle: "Unknown emotion",
                emoji: "🐱",
                baseEmotion: baseEmotion,
                confidence: Double(audioLevel)
            )
        }
        
        return detailedEmotion
    }
    
    /// Reset all state
    nonisolated func reset() {
        lock.lock()
        defer { lock.unlock() }
        
        emotionHistory.removeAll()
        audioLevelHistory.removeAll()
        soundStartTime = nil
        lastSoundTime = nil
    }
    
    // MARK: - Private Refinement Methods
    
    private nonisolated func refineHappy(isLoud: Bool, duration: TimeInterval, repetitionCount: Int) -> DetailedEmotion {
        if repetitionCount == 0 {
            return .greeting()
        }
        
        if repetitionCount >= 2 {
            return .playful()
        }
        
        return .relaxed()
    }
    
    private nonisolated func refineHungry(isLoud: Bool, duration: TimeInterval, repetitionCount: Int) -> DetailedEmotion {
        if isLoud && repetitionCount >= 2 {
            return .demanding()
        }
        
        if duration > longDurationThreshold {
            return .begging()
        }
        
        return .asking()
    }
    
    private nonisolated func refineAngry(isLoud: Bool, duration: TimeInterval) -> DetailedEmotion {
        if isLoud {
            return .furious()
        }
        
        return .warning()
    }
    
    private nonisolated func refineLonely(isLoud: Bool, duration: TimeInterval) -> DetailedEmotion {
        if duration > veryLongDurationThreshold && isLoud {
            return .matingCall()
        }
        
        if duration > longDurationThreshold {
            return .calling()
        }
        
        if isLoud {
            return .complaining()
        }
        
        return .bored()
    }
    
    // MARK: - Private Helpers
    
    private nonisolated func updateSoundTiming(now: Date) {
        if let lastTime = lastSoundTime {
            let gap = now.timeIntervalSince(lastTime)
            if gap > 1.0 {
                soundStartTime = now
            }
        } else {
            soundStartTime = now
        }
        lastSoundTime = now
    }
    
    private nonisolated func updateAudioLevelHistory(level: Float) {
        audioLevelHistory.append(level)
        if audioLevelHistory.count > maxAudioLevelHistory {
            audioLevelHistory.removeFirst()
        }
    }
    
    private nonisolated func getSmoothedAudioLevel() -> Float {
        guard !audioLevelHistory.isEmpty else { return 0 }
        return audioLevelHistory.reduce(0, +) / Float(audioLevelHistory.count)
    }
    
    private nonisolated func getSoundDuration() -> TimeInterval {
        guard let start = soundStartTime, let last = lastSoundTime else { return 0 }
        return last.timeIntervalSince(start)
    }
    
    private nonisolated func getRepetitionCount(for emotion: String, within window: TimeInterval) -> Int {
        let now = Date()
        let cutoff = now.addingTimeInterval(-window)
        
        return emotionHistory.filter { entry in
            entry.emotion.lowercased() == emotion.lowercased() &&
            entry.timestamp > cutoff
        }.count
    }
    
    private nonisolated func addToHistory(emotion: String, at time: Date) {
        emotionHistory.append((emotion: emotion.lowercased(), timestamp: time))
        
        let cutoff = time.addingTimeInterval(-repetitionWindow * 2)
        emotionHistory.removeAll { $0.timestamp < cutoff }
    }
}
