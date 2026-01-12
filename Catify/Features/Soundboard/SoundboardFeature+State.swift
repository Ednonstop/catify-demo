import ComposableArchitecture
import Foundation

// MARK: - Soundboard State

extension SoundboardFeature {
    
    @ObservableState
    struct State: Equatable {
        /// All available sounds
        var sounds: [CatSound] = []
        
        /// All categories
        var categories: [CatSoundCategory] = []
        
        /// Currently selected category filter (nil = all)
        var selectedCategory: CatSoundCategory? = nil
        
        /// Currently playing sound
        var currentlyPlayingSound: CatSound? = nil
        
        /// Is any sound currently playing
        var isPlaying: Bool = false
        
        // MARK: - Computed Properties
        
        /// Filtered sounds based on selected category
        var filteredSounds: [CatSound] {
            guard let category = selectedCategory else {
                return sounds
            }
            return sounds.filter { $0.category == category }
        }
        
        /// Sounds grouped by category
        var soundsByCategory: [CatSoundCategory: [CatSound]] {
            Dictionary(grouping: sounds, by: { $0.category })
        }
    }
}
