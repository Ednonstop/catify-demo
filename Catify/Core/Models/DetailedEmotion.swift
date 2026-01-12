import Foundation

// MARK: - Detailed Emotion

struct DetailedEmotion: Equatable, Sendable {
    let title: String
    let subtitle: String
    let emoji: String
    let baseEmotion: String
    let confidence: Double
    
    var catEmotion: CatEmotion? {
        CatEmotion(rawValue: baseEmotion) ?? CatEmotion.allCases.first { $0.displayName == baseEmotion }
    }
    
    var humanTranslation: String {
        switch title {
        case "Greeting": return "Hello there! Nice to see you!"
        case "Playful": return "Let's play! I'm so excited!"
        case "Relaxed": return "Everything is perfect right now~"
        case "Demanding": return "FOOD! NOW! I'm starving here!"
        case "Begging": return "Pleeeease... can I have some food?"
        case "Asking": return "Excuse me, is it dinner time yet?"
        case "Furious": return "I'M SO MAD! LEAVE ME ALONE!"
        case "Warning": return "Back off... this is your only warning."
        case "Mating Call": return "Is anyone out there? I need company!"
        case "Calling": return "Where is everyone? Come here!"
        case "Complaining": return "Nobody pays attention to me..."
        case "Bored": return "Nothing interesting happening..."
        case "Purring": return "I'm so content and happy..."
        default: return catEmotion?.humanTranslation ?? "Meow..."
        }
    }
    
    var isPurr: Bool { baseEmotion == "Purr" }
}

// MARK: - Factory Methods

extension DetailedEmotion {
    static func greeting(confidence: Double = 0.85) -> DetailedEmotion {
        DetailedEmotion(title: "Greeting", subtitle: "Short chirp to say hello", emoji: "👋", baseEmotion: "Happy", confidence: confidence)
    }
    
    static func playful(confidence: Double = 0.85) -> DetailedEmotion {
        DetailedEmotion(title: "Playful", subtitle: "Excited, wants attention", emoji: "🧶", baseEmotion: "Happy", confidence: confidence)
    }
    
    static func relaxed(confidence: Double = 0.85) -> DetailedEmotion {
        DetailedEmotion(title: "Relaxed", subtitle: "Calm and happy", emoji: "😌", baseEmotion: "Happy", confidence: confidence)
    }
    
    static func demanding(confidence: Double = 0.85) -> DetailedEmotion {
        DetailedEmotion(title: "Demanding", subtitle: "Insistent, wants food now", emoji: "🍽️", baseEmotion: "Hungry", confidence: confidence)
    }
    
    static func begging(confidence: Double = 0.85) -> DetailedEmotion {
        DetailedEmotion(title: "Begging", subtitle: "Pleading, prolonged cry", emoji: "🥺", baseEmotion: "Hungry", confidence: confidence)
    }
    
    static func asking(confidence: Double = 0.85) -> DetailedEmotion {
        DetailedEmotion(title: "Asking", subtitle: "Politely requesting food", emoji: "🥘", baseEmotion: "Hungry", confidence: confidence)
    }
    
    static func furious(confidence: Double = 0.85) -> DetailedEmotion {
        DetailedEmotion(title: "Furious", subtitle: "Very upset, loud hissing", emoji: "🤬", baseEmotion: "Angry", confidence: confidence)
    }
    
    static func warning(confidence: Double = 0.85) -> DetailedEmotion {
        DetailedEmotion(title: "Warning", subtitle: "Defensive, stay away", emoji: "⚠️", baseEmotion: "Angry", confidence: confidence)
    }
    
    static func matingCall(confidence: Double = 0.85) -> DetailedEmotion {
        DetailedEmotion(title: "Mating Call", subtitle: "Looking for companionship", emoji: "💘", baseEmotion: "Lonely", confidence: confidence)
    }
    
    static func calling(confidence: Double = 0.85) -> DetailedEmotion {
        DetailedEmotion(title: "Calling", subtitle: "Looking for someone", emoji: "📢", baseEmotion: "Lonely", confidence: confidence)
    }
    
    static func complaining(confidence: Double = 0.85) -> DetailedEmotion {
        DetailedEmotion(title: "Complaining", subtitle: "Feeling neglected", emoji: "😒", baseEmotion: "Lonely", confidence: confidence)
    }
    
    static func bored(confidence: Double = 0.85) -> DetailedEmotion {
        DetailedEmotion(title: "Bored", subtitle: "Nothing to do", emoji: "🥱", baseEmotion: "Lonely", confidence: confidence)
    }
    
    static func purring(confidence: Double = 0.85) -> DetailedEmotion {
        DetailedEmotion(title: "Purring", subtitle: "Content and relaxed", emoji: "😻", baseEmotion: "Purr", confidence: confidence)
    }
}
