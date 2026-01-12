import Foundation

// MARK: - Translation Mode

enum TranslationMode: String, CaseIterable, Codable, Equatable, Sendable {
    case humanToCat = "humanToCat"
    case catToHuman = "catToHuman"
    
    var displayName: String {
        switch self {
        case .humanToCat:
            return "Human → Cat"
        case .catToHuman:
            return "Cat → Human"
        }
    }
    
    var icon: String {
        switch self {
        case .humanToCat:
            return "person.wave.2"
        case .catToHuman:
            return "cat"
        }
    }
}
