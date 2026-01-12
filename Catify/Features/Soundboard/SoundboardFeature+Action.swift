import ComposableArchitecture
import Foundation

// MARK: - Soundboard Actions

extension SoundboardFeature {
    
    @CasePathable
    enum Action: Sendable {
        /// View appeared
        case onAppear
        
        /// Category filter selected
        case categorySelected(CatSoundCategory?)
        
        /// Sound button tapped
        case soundTapped(CatSound)
        
        /// Sound finished playing
        case soundFinished
        
        /// Stop current sound
        case stopSound
    }
}
