import Foundation

// MARK: - Prediction Smoother

/// Smooths raw ML predictions to prevent UI flickering
/// Uses a rolling buffer and requires a label to appear > threshold to be emitted
final class PredictionSmoother: @unchecked Sendable {
    
    // MARK: - Configuration
    
    private let bufferSize: Int
    private let threshold: Double
    
    // MARK: - State (thread-safe via internal lock)
    
    private let lock = NSLock()
    private nonisolated(unsafe) var buffer: [String] = []
    private nonisolated(unsafe) var lastEmittedLabel: String?
    
    // MARK: - Init
    
    /// Creates a new PredictionSmoother
    /// - Parameters:
    ///   - bufferSize: Number of recent predictions to keep (default: 8)
    ///   - threshold: Percentage of buffer that must match (default: 0.65 = 65%)
    nonisolated init(bufferSize: Int = 8, threshold: Double = 0.65) {
        self.bufferSize = bufferSize
        self.threshold = threshold
    }
    
    // MARK: - Public Methods
    
    /// Add a new prediction to the buffer and return smoothed result
    /// - Parameter label: The raw prediction label from ML model
    /// - Returns: The stabilized label if confidence threshold is met, nil otherwise
    nonisolated func addPrediction(_ label: String) -> String? {
        lock.lock()
        defer { lock.unlock() }
        
        buffer.append(label)
        
        if buffer.count > bufferSize {
            buffer.removeFirst()
        }
        
        let counts = Dictionary(grouping: buffer, by: { $0 })
            .mapValues { $0.count }
        
        guard let (mostCommonLabel, count) = counts.max(by: { $0.value < $1.value }) else {
            return nil
        }
        
        let percentage = Double(count) / Double(buffer.count)
        
        if percentage >= threshold {
            if mostCommonLabel != lastEmittedLabel || lastEmittedLabel == nil {
                lastEmittedLabel = mostCommonLabel
                return mostCommonLabel
            }
            return mostCommonLabel
        }
        
        return nil
    }
    
    /// Reset the smoother state
    nonisolated func reset() {
        lock.lock()
        defer { lock.unlock() }
        buffer.removeAll()
        lastEmittedLabel = nil
    }
}
