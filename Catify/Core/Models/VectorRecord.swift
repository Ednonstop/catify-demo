import Foundation
import SwiftData

// MARK: - Vector Record Model

@Model
final class VectorRecord {
    var id: UUID = UUID()
    var emotionRaw: String = CatEmotion.happy.rawValue
    var userText: String?
    var embeddingData: Data = Data()
    var createdAt: Date = Date()
    
    var cat: Cat?
    
    var emotion: CatEmotion {
        get { CatEmotion(rawValue: emotionRaw) ?? .happy }
        set { emotionRaw = newValue.rawValue }
    }
    
    init(
        id: UUID = UUID(),
        emotion: CatEmotion,
        userText: String? = nil,
        embeddingData: Data,
        createdAt: Date = Date(),
        cat: Cat? = nil
    ) {
        self.id = id
        self.emotionRaw = emotion.rawValue
        self.userText = userText
        self.embeddingData = embeddingData
        self.createdAt = createdAt
        self.cat = cat
    }
}

// MARK: - Vector Record DTO

struct VectorRecordDTO: Equatable, Identifiable, Sendable {
    let id: UUID
    let catId: UUID
    var emotion: CatEmotion
    var userText: String
    var embedding: [Float]
    var createdAt: Date

    init(
        id: UUID = UUID(),
        catId: UUID,
        emotion: CatEmotion,
        userText: String = "",
        embedding: [Float],
        createdAt: Date = Date()
    ) {
        self.id = id
        self.catId = catId
        self.emotion = emotion
        self.userText = userText
        self.embedding = embedding
        self.createdAt = createdAt
    }

    init(from record: VectorRecord) throws {
        guard let catId = record.cat?.id else {
            throw VectorRecordDecodingError.missingCat
        }
        self.id = record.id
        self.catId = catId
        self.emotion = record.emotion
        self.userText = record.userText ?? ""
        self.embedding = try Self.decodeEmbedding(from: record.embeddingData)
        self.createdAt = record.createdAt
    }

    static func encodeEmbedding(_ embedding: [Float]) throws -> Data {
        try JSONEncoder().encode(embedding)
    }

    static func decodeEmbedding(from data: Data) throws -> [Float] {
        try JSONDecoder().decode([Float].self, from: data)
    }
}

enum VectorRecordDecodingError: Error {
    case missingCat
}
