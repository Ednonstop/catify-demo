import ComposableArchitecture
import Foundation

// MARK: - Soundboard Feature

/// TCA Feature for the Cat Soundboard
/// Plays pre-recorded cat sounds organized by emotion categories
@Reducer
struct SoundboardFeature {
    
    // MARK: - Dependencies
    
    @Dependency(\.continuousClock) var clock
    @Dependency(\.haptics) var haptics
    
    // MARK: - Reducer Body
    
    var body: some ReducerOf<Self> {
        Reduce { state, action in
            switch action {
            case .onAppear:
                state.sounds = CatSound.allSounds
                state.categories = CatSoundCategory.allCases
                return .none
                
            case let .categorySelected(category):
                state.selectedCategory = category
                return .run { _ in
                    await haptics.impact(.light)
                }
                
            case let .soundTapped(sound):
                guard !state.isPlaying else { return .none }
                state.currentlyPlayingSound = sound
                state.isPlaying = true
                
                return .run { send in
                    await haptics.impact(.medium)
                    // Simulate sound playback duration
                    try await clock.sleep(for: .milliseconds(Int(sound.duration * 1000)))
                    await send(.soundFinished)
                }
                
            case .soundFinished:
                state.isPlaying = false
                state.currentlyPlayingSound = nil
                return .none
                
            case .stopSound:
                state.isPlaying = false
                state.currentlyPlayingSound = nil
                return .none
            }
        }
    }
}

// MARK: - Cat Sound Model

struct CatSound: Identifiable, Equatable, Sendable {
    let id: String
    let name: String
    let emoji: String
    let category: CatSoundCategory
    let duration: TimeInterval
    let filename: String
    
    static let allSounds: [CatSound] = [
        // Happy
        CatSound(id: "purr_1", name: "Content Purr", emoji: "😻", category: .happy, duration: 2.0, filename: "purr_content"),
        CatSound(id: "purr_2", name: "Loud Purr", emoji: "🥰", category: .happy, duration: 1.5, filename: "purr_loud"),
        CatSound(id: "chirp_1", name: "Happy Chirp", emoji: "😸", category: .happy, duration: 0.8, filename: "chirp_happy"),
        CatSound(id: "trill_1", name: "Greeting Trill", emoji: "😺", category: .happy, duration: 0.6, filename: "trill_greeting"),
        
        // Hungry
        CatSound(id: "meow_demand", name: "Demanding Meow", emoji: "😾", category: .hungry, duration: 1.2, filename: "meow_demand"),
        CatSound(id: "meow_feed", name: "Feed Me!", emoji: "🍽️", category: .hungry, duration: 1.0, filename: "meow_feed"),
        CatSound(id: "meow_long", name: "Long Meow", emoji: "😿", category: .hungry, duration: 2.5, filename: "meow_long"),
        
        // Playful
        CatSound(id: "chirp_play", name: "Play Chirp", emoji: "🎮", category: .playful, duration: 0.5, filename: "chirp_play"),
        CatSound(id: "meow_excited", name: "Excited Meow", emoji: "🎉", category: .playful, duration: 0.8, filename: "meow_excited"),
        CatSound(id: "trill_play", name: "Playful Trill", emoji: "🐱", category: .playful, duration: 0.7, filename: "trill_play"),
        
        // Angry
        CatSound(id: "hiss", name: "Hiss", emoji: "😠", category: .angry, duration: 1.0, filename: "hiss"),
        CatSound(id: "growl", name: "Growl", emoji: "😤", category: .angry, duration: 1.5, filename: "growl"),
        CatSound(id: "yowl", name: "Warning Yowl", emoji: "⚠️", category: .angry, duration: 2.0, filename: "yowl"),
        
        // Curious
        CatSound(id: "meow_curious", name: "Curious Meow", emoji: "🤔", category: .curious, duration: 0.8, filename: "meow_curious"),
        CatSound(id: "chirp_bird", name: "Bird Watch Chirp", emoji: "🐦", category: .curious, duration: 0.4, filename: "chirp_bird"),
        CatSound(id: "trill_question", name: "Question Trill", emoji: "❓", category: .curious, duration: 0.5, filename: "trill_question"),
        
        // Sleepy
        CatSound(id: "purr_sleepy", name: "Sleepy Purr", emoji: "😴", category: .sleepy, duration: 3.0, filename: "purr_sleepy"),
        CatSound(id: "yawn", name: "Big Yawn", emoji: "🥱", category: .sleepy, duration: 2.0, filename: "yawn"),
        CatSound(id: "snore", name: "Cute Snore", emoji: "💤", category: .sleepy, duration: 2.5, filename: "snore")
    ]
}

// MARK: - Cat Sound Category

enum CatSoundCategory: String, CaseIterable, Identifiable, Sendable {
    case happy
    case hungry
    case playful
    case angry
    case curious
    case sleepy
    
    var id: String { rawValue }
    
    var displayName: String {
        switch self {
        case .happy: return "Happy"
        case .hungry: return "Hungry"
        case .playful: return "Playful"
        case .angry: return "Angry"
        case .curious: return "Curious"
        case .sleepy: return "Sleepy"
        }
    }
    
    var emoji: String {
        switch self {
        case .happy: return "😻"
        case .hungry: return "🍽️"
        case .playful: return "🎮"
        case .angry: return "😾"
        case .curious: return "🤔"
        case .sleepy: return "😴"
        }
    }
    
    var color: String {
        switch self {
        case .happy: return "FF9500"   // Orange
        case .hungry: return "FF6B6B"  // Red
        case .playful: return "5AC8FA" // Blue
        case .angry: return "FF3B30"   // Red
        case .curious: return "AF52DE" // Purple
        case .sleepy: return "8E8E93"  // Gray
        }
    }
}
