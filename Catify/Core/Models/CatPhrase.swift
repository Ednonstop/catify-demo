import Foundation
import CryptoKit

// MARK: - Time Of Day

enum TimeOfDay: String, Codable, CaseIterable, Equatable, Sendable {
    case any
    case morning
    case day
    case evening
    case night
    
    static func current() -> TimeOfDay {
        let hour = Calendar.current.component(.hour, from: Date())
        switch hour {
        case 5..<12: return .morning
        case 12..<17: return .day
        case 17..<21: return .evening
        default: return .night
        }
    }
    
    func matches(_ filter: TimeOfDay) -> Bool {
        filter == .any || self == filter
    }
}

// MARK: - Cat Phrase

struct CatPhrase: Codable, Identifiable, Equatable, Sendable {
    let text: String
    let emoji: String
    let intensity: Int
    let timeOfDay: TimeOfDay
    let emotion: String
    
    var id: String { stableHash }
    
    var stableHash: String {
        Self.generateStableHash(text: text, emotion: emotion)
    }
    
    static func generateStableHash(text: String, emotion: String) -> String {
        let combined = "\(emotion):\(text)"
        let data = Data(combined.utf8)
        let hash = SHA256.hash(data: data)
        return hash.compactMap { String(format: "%02x", $0) }.joined().prefix(16).description
    }
    
    enum CodingKeys: String, CodingKey {
        case text, emoji, intensity, timeOfDay
    }
    
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.text = try container.decode(String.self, forKey: .text)
        self.emoji = try container.decode(String.self, forKey: .emoji)
        self.intensity = try container.decode(Int.self, forKey: .intensity)
        let timeString = try container.decode(String.self, forKey: .timeOfDay)
        self.timeOfDay = TimeOfDay(rawValue: timeString) ?? .any
        self.emotion = ""
    }
    
    init(text: String, emoji: String, intensity: Int, timeOfDay: TimeOfDay, emotion: String) {
        self.text = text
        self.emoji = emoji
        self.intensity = intensity
        self.timeOfDay = timeOfDay
        self.emotion = emotion
    }
    
    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(text, forKey: .text)
        try container.encode(emoji, forKey: .emoji)
        try container.encode(intensity, forKey: .intensity)
        try container.encode(timeOfDay.rawValue, forKey: .timeOfDay)
    }
}

// MARK: - Phrase Bank JSON Structure

struct PhraseBankJSON: Codable {
    let emotions: [String: [CatPhrase]]
}
