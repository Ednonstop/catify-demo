import Foundation
import SwiftData

// MARK: - Translation Record Model

@Model
final class TranslationRecord {
    var id: UUID = UUID()
    var modeRaw: String = TranslationMode.humanToCat.rawValue
    var inputText: String?
    var outputText: String = ""
    var emotionRaw: String = CatEmotion.happy.rawValue
    var confidence: Double = 0.0
    var audioFileName: String?
    @Attribute(.externalStorage) var audioData: Data?
    var createdAt: Date = Date()
    var isFavorite: Bool = false
    var isCorrection: Bool = false
    var originalAIText: String?
    var snapshotCatId: UUID?
    var snapshotCatName: String = ""
    var snapshotCatGradientIndex: Int = 0
    @Attribute(.externalStorage) var snapshotCatImageData: Data?
    
    var cat: Cat?
    
    var mode: TranslationMode {
        get { TranslationMode(rawValue: modeRaw) ?? .humanToCat }
        set { modeRaw = newValue.rawValue }
    }
    
    var emotion: CatEmotion {
        get { CatEmotion(rawValue: emotionRaw) ?? .happy }
        set { emotionRaw = newValue.rawValue }
    }
    
    init(
        id: UUID = UUID(),
        mode: TranslationMode,
        inputText: String? = nil,
        outputText: String,
        emotion: CatEmotion,
        confidence: Double,
        audioFileName: String? = nil,
        audioData: Data? = nil,
        createdAt: Date = Date(),
        cat: Cat? = nil,
        isFavorite: Bool = false,
        isCorrection: Bool = false,
        originalAIText: String? = nil,
        snapshotCatId: UUID? = nil,
        snapshotCatName: String = "",
        snapshotCatGradientIndex: Int = 0,
        snapshotCatImageData: Data? = nil
    ) {
        self.id = id
        self.modeRaw = mode.rawValue
        self.inputText = inputText
        self.outputText = outputText
        self.emotionRaw = emotion.rawValue
        self.confidence = confidence
        self.audioFileName = audioFileName
        self.audioData = audioData
        self.createdAt = createdAt
        self.cat = cat
        self.isFavorite = isFavorite
        self.isCorrection = isCorrection
        self.originalAIText = originalAIText
        self.snapshotCatId = snapshotCatId
        self.snapshotCatName = snapshotCatName
        self.snapshotCatGradientIndex = snapshotCatGradientIndex
        self.snapshotCatImageData = snapshotCatImageData
    }
}

// MARK: - Translation Record DTO

struct TranslationRecordDTO: Equatable, Identifiable, Sendable {
    let id: UUID
    var mode: TranslationMode
    var inputText: String?
    var outputText: String
    var emotion: CatEmotion
    var confidence: Double
    var audioFileName: String?
    var audioData: Data?
    var createdAt: Date
    var catId: UUID?
    var snapshotCatId: UUID?
    var snapshotCatName: String
    var snapshotCatGradientIndex: Int
    var snapshotCatImageData: Data?
    var isFavorite: Bool
    var isCorrection: Bool
    var originalAIText: String?
    
    init(from record: TranslationRecord) {
        self.id = record.id
        self.mode = record.mode
        self.inputText = record.inputText
        self.outputText = record.outputText
        self.emotion = record.emotion
        self.confidence = record.confidence
        self.audioFileName = record.audioFileName
        self.audioData = record.audioData
        self.createdAt = record.createdAt
        self.catId = record.cat?.id
        self.snapshotCatId = record.snapshotCatId
        self.snapshotCatName = record.snapshotCatName
        self.snapshotCatGradientIndex = record.snapshotCatGradientIndex
        self.snapshotCatImageData = record.snapshotCatImageData
        self.isFavorite = record.isFavorite
        self.isCorrection = record.isCorrection
        self.originalAIText = record.originalAIText
    }
    
    init(
        id: UUID = UUID(),
        mode: TranslationMode,
        inputText: String? = nil,
        outputText: String,
        emotion: CatEmotion,
        confidence: Double,
        audioFileName: String? = nil,
        audioData: Data? = nil,
        createdAt: Date = Date(),
        catId: UUID? = nil,
        snapshotCatId: UUID? = nil,
        snapshotCatName: String = "",
        snapshotCatGradientIndex: Int = 0,
        snapshotCatImageData: Data? = nil,
        isFavorite: Bool = false,
        isCorrection: Bool = false,
        originalAIText: String? = nil
    ) {
        self.id = id
        self.mode = mode
        self.inputText = inputText
        self.outputText = outputText
        self.emotion = emotion
        self.confidence = confidence
        self.audioFileName = audioFileName
        self.audioData = audioData
        self.createdAt = createdAt
        self.catId = catId
        self.snapshotCatId = snapshotCatId
        self.snapshotCatName = snapshotCatName
        self.snapshotCatGradientIndex = snapshotCatGradientIndex
        self.snapshotCatImageData = snapshotCatImageData
        self.isFavorite = isFavorite
        self.isCorrection = isCorrection
        self.originalAIText = originalAIText
    }
}
