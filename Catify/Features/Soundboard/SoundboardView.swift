import SwiftUI
import ComposableArchitecture

// MARK: - Soundboard View

struct SoundboardView: View {
    @Bindable var store: StoreOf<SoundboardFeature>
    
    var body: some View {
        ZStack {
            // Background
            Color.appBackground
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Header
                headerView
                
                // Category Filter
                categoryFilterView
                    .padding(.vertical, Spacing.md)
                
                // Sound Grid
                soundGridView
            }
        }
        .onAppear {
            store.send(.onAppear)
        }
    }
    
    // MARK: - Header View
    
    private var headerView: some View {
        VStack(spacing: Spacing.xs) {
            Text("🎵")
                .font(.system(size: 40))
            
            Text("Cat Soundboard")
                .font(.appTitle())
                .foregroundStyle(Color.appTextPrimary)
            
            Text("Tap to play cat sounds")
                .font(.appBody())
                .foregroundStyle(Color.appTextSecondary)
        }
        .padding(.top, Spacing.lg)
        .padding(.bottom, Spacing.md)
    }
    
    // MARK: - Category Filter
    
    private var categoryFilterView: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: Spacing.sm) {
                // All button
                categoryButton(nil, label: "All", emoji: "🐱")
                
                // Category buttons
                ForEach(store.categories) { category in
                    categoryButton(category, label: category.displayName, emoji: category.emoji)
                }
            }
            .padding(.horizontal, Spacing.lg)
        }
    }
    
    private func categoryButton(_ category: CatSoundCategory?, label: String, emoji: String) -> some View {
        let isSelected = store.selectedCategory == category
        
        return Button {
            store.send(.categorySelected(category))
        } label: {
            HStack(spacing: Spacing.xs) {
                Text(emoji)
                    .font(.system(size: 16))
                Text(label)
                    .font(.appCaption(weight: .semibold))
            }
            .padding(.horizontal, Spacing.md)
            .padding(.vertical, Spacing.sm)
            .background(
                Capsule()
                    .fill(isSelected ? Color.appPrimary : Color.appCardBackground)
            )
            .foregroundStyle(isSelected ? .white : Color.appTextPrimary)
        }
        .buttonStyle(BouncyButtonStyle())
    }
    
    // MARK: - Sound Grid
    
    private var soundGridView: some View {
        ScrollView {
            LazyVGrid(
                columns: [
                    GridItem(.flexible(), spacing: Spacing.md),
                    GridItem(.flexible(), spacing: Spacing.md)
                ],
                spacing: Spacing.md
            ) {
                ForEach(store.filteredSounds) { sound in
                    soundButton(sound)
                }
            }
            .padding(.horizontal, Spacing.lg)
            .padding(.bottom, Spacing.xxl)
        }
    }
    
    private func soundButton(_ sound: CatSound) -> some View {
        let isPlaying = store.currentlyPlayingSound?.id == sound.id
        
        return Button {
            if isPlaying {
                store.send(.stopSound)
            } else {
                store.send(.soundTapped(sound))
            }
        } label: {
            VStack(spacing: Spacing.sm) {
                // Emoji with animation
                ZStack {
                    Circle()
                        .fill(Color(hex: sound.category.color).opacity(0.15))
                        .frame(width: 60, height: 60)
                    
                    Text(sound.emoji)
                        .font(.system(size: 32))
                        .scaleEffect(isPlaying ? 1.2 : 1.0)
                        .animation(.easeInOut(duration: 0.3).repeatForever(autoreverses: true), value: isPlaying)
                }
                
                // Sound name
                Text(sound.name)
                    .font(.appSubtitle())
                    .foregroundStyle(Color.appTextPrimary)
                    .lineLimit(1)
                
                // Category badge
                Text(sound.category.displayName)
                    .font(.appCaption())
                    .foregroundStyle(Color(hex: sound.category.color))
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, Spacing.lg)
            .padding(.horizontal, Spacing.md)
            .background(
                RoundedRectangle(cornerRadius: CornerRadius.large)
                    .fill(Color.appCardBackground)
                    .shadow(
                        color: isPlaying ? Color(hex: sound.category.color).opacity(0.3) : .black.opacity(0.05),
                        radius: isPlaying ? 12 : 6
                    )
            )
            .overlay(
                RoundedRectangle(cornerRadius: CornerRadius.large)
                    .stroke(
                        isPlaying ? Color(hex: sound.category.color) : Color.clear,
                        lineWidth: 2
                    )
            )
        }
        .buttonStyle(BouncyButtonStyle())
    }
}

// MARK: - Preview

#Preview {
    SoundboardView(
        store: Store(initialState: SoundboardFeature.State()) {
            SoundboardFeature()
        }
    )
}
