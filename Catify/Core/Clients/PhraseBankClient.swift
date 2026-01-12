import Foundation
import Dependencies

// MARK: - Phrase Bank Client

struct PhraseBankClient: Sendable {
    var loadPhrases: @Sendable () async throws -> Void
    var phraseForEmotion: @Sendable (_ emotion: CatEmotion, _ intensity: Int, _ timeOfDay: TimeOfDay) async throws -> CatPhrase
    var phrasesForEmotion: @Sendable (_ emotion: CatEmotion) async -> [CatPhrase]
    var allEmotions: @Sendable () async -> [String]
}

// MARK: - Dependency Key

extension PhraseBankClient: DependencyKey {
    static let liveValue: PhraseBankClient = {
        let storage = PhraseBankStorage()
        
        return PhraseBankClient(
            loadPhrases: {
                try await storage.loadPhrases()
            },
            phraseForEmotion: { emotion, intensity, timeOfDay in
                try await storage.phrase(for: emotion, intensity: intensity, timeOfDay: timeOfDay)
            },
            phrasesForEmotion: { emotion in
                await storage.phrases(for: emotion)
            },
            allEmotions: {
                await storage.allEmotions()
            }
        )
    }()
    
    static let previewValue: PhraseBankClient = {
        let storage = PhraseBankStorage.preview
        
        return PhraseBankClient(
            loadPhrases: { },
            phraseForEmotion: { emotion, _, _ in
                CatPhrase(text: "Preview phrase for \(emotion.displayName)", emoji: emotion.emoji, intensity: 3, timeOfDay: .any, emotion: emotion.rawValue)
            },
            phrasesForEmotion: { emotion in
                [CatPhrase(text: "Preview phrase for \(emotion.displayName)", emoji: emotion.emoji, intensity: 3, timeOfDay: .any, emotion: emotion.rawValue)]
            },
            allEmotions: {
                CatEmotion.allCases.map { $0.rawValue }
            }
        )
    }()
    
    static let testValue = PhraseBankClient(
        loadPhrases: { },
        phraseForEmotion: { emotion, _, _ in
            CatPhrase(text: "Test phrase for \(emotion.displayName)", emoji: emotion.emoji, intensity: 3, timeOfDay: .any, emotion: emotion.rawValue)
        },
        phrasesForEmotion: { emotion in
            [CatPhrase(text: "Test phrase for \(emotion.displayName)", emoji: emotion.emoji, intensity: 3, timeOfDay: .any, emotion: emotion.rawValue)]
        },
        allEmotions: {
            CatEmotion.allCases.map { $0.rawValue }
        }
    )
}

// MARK: - Dependency Values

extension DependencyValues {
    var phraseBank: PhraseBankClient {
        get { self[PhraseBankClient.self] }
        set { self[PhraseBankClient.self] = newValue }
    }
}

// MARK: - Phrase Bank Storage

private actor PhraseBankStorage {
    private var emotions: [String: [CatPhrase]] = [:]
    private var isLoaded: Bool = false
    
    func loadPhrases() throws {
        guard !isLoaded else { return }
        
        guard let url = Bundle.main.url(forResource: "PhraseBank", withExtension: "json") else {
            throw PhraseBankError.fileNotFound
        }
        
        let data = try Data(contentsOf: url)
        
        // Decode as dictionary directly [String: [SimpleCatPhrase]]
        let rawPhrases = try JSONDecoder().decode([String: [SimpleCatPhrase]].self, from: data)
        
        emotions = rawPhrases.mapValues { phrases in
            phrases.map { phrase in
                CatPhrase(
                    text: phrase.text,
                    emoji: phrase.emoji,
                    intensity: phrase.intensity,
                    timeOfDay: TimeOfDay(rawValue: phrase.timeOfDay) ?? .any,
                    emotion: ""
                )
            }
        }
        
        isLoaded = true
    }
    
    func phrase(for emotion: CatEmotion, intensity: Int, timeOfDay: TimeOfDay) throws -> CatPhrase {
        let emotionKey = emotion.rawValue
        
        guard let emotionPhrases = emotions[emotionKey], !emotionPhrases.isEmpty else {
            return CatPhrase(text: emotion.humanTranslation, emoji: emotion.emoji, intensity: intensity, timeOfDay: timeOfDay, emotion: emotionKey)
        }
        
        let matchingPhrases = emotionPhrases.filter { phrase in
            phrase.timeOfDay.matches(timeOfDay) && phrase.intensity == intensity
        }
        
        if let phrase = matchingPhrases.randomElement() {
            return phrase
        }
        
        let intensityMatches = emotionPhrases.filter { abs($0.intensity - intensity) <= 1 }
        if let phrase = intensityMatches.randomElement() {
            return phrase
        }
        
        return emotionPhrases.randomElement() ?? CatPhrase(text: emotion.humanTranslation, emoji: emotion.emoji, intensity: intensity, timeOfDay: timeOfDay, emotion: emotionKey)
    }
    
    func phrases(for emotion: CatEmotion) -> [CatPhrase] {
        emotions[emotion.rawValue] ?? []
    }
    
    func allEmotions() -> [String] {
        Array(emotions.keys).sorted()
    }
    
    static let preview: PhraseBankStorage = {
        let storage = PhraseBankStorage()
        return storage
    }()
}

// MARK: - Errors

enum PhraseBankError: LocalizedError {
    case fileNotFound
    case decodingError(Error)
    
    var errorDescription: String? {
        switch self {
        case .fileNotFound:
            return "PhraseBank.json file not found"
        case .decodingError(let error):
            return "Failed to decode phrase bank: \(error.localizedDescription)"
        }
    }
}

// MARK: - Simple Cat Phrase for JSON Decoding

private struct SimpleCatPhrase: Codable {
    let text: String
    let emoji: String
    let intensity: Int
    let timeOfDay: String
}
