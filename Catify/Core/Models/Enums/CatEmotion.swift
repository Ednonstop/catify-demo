import Foundation

// MARK: - Cat Emotion

enum CatEmotion: String, CaseIterable, Codable, Equatable, Sendable {
    case happy = "Happy"
    case hungry = "Hungry"
    case angry = "Angry"
    case playful = "Playful"
    case sleepy = "Sleepy"
    case curious = "Curious"
    case loving = "Loving"
    case warning = "Warning"
    case tired = "Tired"
    case annoyed = "Annoyed"
    case scared = "Scared"
    case affectionate = "Affectionate"
    case demanding = "Demanding"
    case content = "Content"
    case purr = "Purr"
    
    var displayName: String { rawValue }
    
    var emoji: String {
        switch self {
        case .happy: return "😸"
        case .hungry: return "🍽️"
        case .angry: return "😾"
        case .playful: return "🎾"
        case .sleepy: return "😴"
        case .curious: return "🤔"
        case .loving: return "❤️"
        case .warning: return "⚠️"
        case .tired: return "😪"
        case .annoyed: return "😤"
        case .scared: return "🙀"
        case .affectionate: return "😻"
        case .demanding: return "😼"
        case .content: return "😽"
        case .purr: return "🥰"
        }
    }
    
    var catSound: String {
        switch self {
        case .happy: return "Prrrrr meow meow!"
        case .hungry: return "Meooow mrrrow!"
        case .angry: return "HSSSS! Mrrraow!"
        case .playful: return "Mew mew mrrp!"
        case .sleepy: return "Mrrr... prrrr..."
        case .curious: return "Mrrp? Meow?"
        case .loving: return "Prrrrr mrrrow~"
        case .warning: return "Mrrraow! Hss!"
        case .tired: return "Mrrr... yawn..."
        case .annoyed: return "Mrrp! Hss!"
        case .scared: return "Mrrraow!! Hss!!"
        case .affectionate: return "Prrrr prrrr~"
        case .demanding: return "MEOW! MEOW!"
        case .content: return "Prrrr..."
        case .purr: return "Prrrrrrrrr~"
        }
    }
    
    var humanTranslation: String {
        switch self {
        case .happy: return "I'm feeling great today!"
        case .hungry: return "Feed me right now, human!"
        case .angry: return "Leave me alone!"
        case .playful: return "Let's play! Where's my toy?"
        case .sleepy: return "I need my beauty sleep..."
        case .curious: return "What is that thing?"
        case .loving: return "I love you, human!"
        case .warning: return "Back off! This is my territory!"
        case .tired: return "I'm so exhausted..."
        case .annoyed: return "Stop bothering me!"
        case .scared: return "That thing is scary!"
        case .affectionate: return "Come here, I want cuddles!"
        case .demanding: return "Do what I say NOW!"
        case .content: return "Life is good..."
        case .purr: return "I'm so content and happy..."
        }
    }
    
    var color: String {
        switch self {
        case .happy: return "green"
        case .hungry: return "orange"
        case .angry: return "red"
        case .playful: return "yellow"
        case .sleepy: return "gray"
        case .curious: return "blue"
        case .loving: return "pink"
        case .warning: return "red"
        case .tired: return "gray"
        case .annoyed: return "orange"
        case .scared: return "purple"
        case .affectionate: return "pink"
        case .demanding: return "orange"
        case .content: return "teal"
        case .purr: return "purple"
        }
    }
    
    static var random: CatEmotion {
        allCases.randomElement() ?? .happy
    }
}
