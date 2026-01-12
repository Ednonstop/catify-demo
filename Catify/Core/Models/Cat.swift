import Foundation
import SwiftData

// MARK: - Default Cat Constants

enum DefaultCat {
    static let id = UUID(uuidString: "00000000-0000-0000-0000-000000000001")!
    
    static func isDefault(_ id: UUID) -> Bool {
        id == Self.id
    }
}

// MARK: - Cat Model

@Model
final class Cat {
    var id: UUID = UUID()
    var name: String = ""
    var breed: String = ""
    var gradientIndex: Int = 0
    @Attribute(.externalStorage) var profileImageData: Data?
    var createdAt: Date = Date()
    var updatedAt: Date = Date()
    
    @Relationship(deleteRule: .nullify, inverse: \TranslationRecord.cat)
    var translationRecords: [TranslationRecord]?

    @Relationship(deleteRule: .cascade, inverse: \VectorRecord.cat)
    var vectorRecords: [VectorRecord]?
    
    var translationCount: Int {
        translationRecords?.count ?? 0
    }
    
    init(
        id: UUID = UUID(),
        name: String = "",
        breed: String = "",
        gradientIndex: Int = 0,
        profileImageData: Data? = nil,
        createdAt: Date = Date(),
        updatedAt: Date = Date()
    ) {
        self.id = id
        self.name = name
        self.breed = breed
        self.gradientIndex = gradientIndex
        self.profileImageData = profileImageData
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }
}

// MARK: - Cat DTO

struct CatDTO: Equatable, Identifiable, Hashable, Sendable {
    let id: UUID
    var name: String
    var breed: String
    var gradientIndex: Int
    var profileImageData: Data?
    var translationCount: Int
    var createdAt: Date
    
    init(from cat: Cat) {
        self.id = cat.id
        self.name = cat.name
        self.breed = cat.breed
        self.gradientIndex = cat.gradientIndex
        self.profileImageData = cat.profileImageData
        self.translationCount = cat.translationCount
        self.createdAt = cat.createdAt
    }
    
    init(
        id: UUID = UUID(),
        name: String,
        breed: String = "",
        gradientIndex: Int = 0,
        profileImageData: Data? = nil,
        translationCount: Int = 0,
        createdAt: Date = Date()
    ) {
        self.id = id
        self.name = name
        self.breed = breed
        self.gradientIndex = gradientIndex
        self.profileImageData = profileImageData
        self.translationCount = translationCount
        self.createdAt = createdAt
    }
}

// MARK: - Cat Avatar Gradient

enum CatAvatarGradient: Int, CaseIterable {
    case orangePink = 0
    case bluePurple = 1
    case greenTeal = 2
    case pinkPurple = 3
    case yellowOrange = 4
    case cyanBlue = 5
    case indigoViolet = 6
    case coralRose = 7
    
    var colors: [String] {
        switch self {
        case .orangePink: return ["#FF6B6B", "#FF8E53"]
        case .bluePurple: return ["#667EEA", "#764BA2"]
        case .greenTeal: return ["#11998E", "#38EF7D"]
        case .pinkPurple: return ["#F093FB", "#F5576C"]
        case .yellowOrange: return ["#F6D365", "#FDA085"]
        case .cyanBlue: return ["#4FACFE", "#00F2FE"]
        case .indigoViolet: return ["#6366F1", "#8B5CF6"]
        case .coralRose: return ["#F97171", "#FB7185"]
        }
    }
    
    var emoji: String {
        switch self {
        case .orangePink: return "🐱"
        case .bluePurple: return "😺"
        case .greenTeal: return "😸"
        case .pinkPurple: return "😻"
        case .yellowOrange: return "😼"
        case .cyanBlue: return "🐈"
        case .indigoViolet: return "🐾"
        case .coralRose: return "❤️"
        }
    }
    
    static var random: CatAvatarGradient {
        allCases.randomElement() ?? .orangePink
    }
}
