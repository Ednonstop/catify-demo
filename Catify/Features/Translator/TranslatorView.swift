import SwiftUI
import ComposableArchitecture

// MARK: - Translator View

/// Demo Translator view showcasing SwiftUI + TCA architecture
/// Supports Human → Cat and Cat → Human translation modes
struct TranslatorView: View {
    @Environment(\.colorScheme) private var colorScheme
    @Bindable var store: StoreOf<TranslatorFeature>
    
    @FocusState private var isInputFocused: Bool
    
    // Processing step messages
    private let processingSteps = [
        "Analyzing tone...",
        "Decoding meows...",
        "Translating..."
    ]
    
    var body: some View {
        NavigationStack {
            mainContent
                .navigationTitle("Catify")
                .navigationBarTitleDisplayMode(.inline)
                .background(Color.appBackgroundGradient)
                .onAppear { store.send(.onAppear) }
        }
        .alert(
            "Error",
            isPresented: Binding(
                get: { store.showError },
                set: { _ in store.send(.dismissError) }
            )
        ) {
            Button("OK", role: .cancel) {
                store.send(.dismissError)
            }
        } message: {
            Text(store.errorMessage)
        }
    }
    
    // MARK: - Main Content
    
    private var mainContent: some View {
        ZStack {
            // Background tap to dismiss keyboard
            Color.clear
                .contentShape(Rectangle())
                .onTapGesture {
                    isInputFocused = false
                }
            
            VStack(spacing: 0) {
                // Mode Selector
                modeSelector
                    .padding(.top, 16)
                    .padding(.horizontal, 24)
                    .padding(.bottom, 32)
                
                // Content
                if store.showKeyboard {
                    ScrollView {
                        keyboardInputView
                            .padding(.horizontal, Spacing.lg)
                    }
                    .scrollDismissesKeyboard(.interactively)
                } else {
                    Spacer()
                    
                    if let result = store.currentResult {
                        resultView(result)
                    } else {
                        recordingView
                    }
                    
                    Spacer()
                }
            }
        }
        .padding(.bottom, store.showKeyboard ? 0 : 80)
    }
    
    // MARK: - Mode Selector
    
    private var modeSelector: some View {
        Picker("Translation Mode", selection: Binding(
            get: { store.mode },
            set: { newMode in
                isInputFocused = false
                store.send(.setMode(newMode))
            }
        )) {
            Text("Human → Cat").tag(TranslationMode.humanToCat)
            Text("Cat → Human").tag(TranslationMode.catToHuman)
        }
        .pickerStyle(.segmented)
    }
    
    // MARK: - Recording View
    
    private var recordingView: some View {
        VStack(spacing: Spacing.xl) {
            // Title
            VStack(spacing: Spacing.sm) {
                Text(store.mode == .humanToCat ? "Speak to Your Cat" : "Listen to Your Cat")
                    .font(.appTitle2)
                    .foregroundStyle(Color.appTextPrimary)
                
                Text(store.mode == .humanToCat ? "Tap to record your message" : "Tap to classify cat sounds")
                    .font(.appBody())
                    .foregroundStyle(Color.appTextSecondary)
            }
            
            // Waveform (when recording)
            if store.recordingState == .recording {
                WaveformView(levels: store.audioLevels)
                    .frame(height: 60)
                    .padding(.horizontal, Spacing.xl)
            }
            
            // Processing indicator
            if store.recordingState == .processing {
                processingView
            }
            
            // Real-time emotion indicator (Cat → Human)
            if let emotion = store.currentClassifiedEmotion {
                emotionIndicator(emotion)
            }
            
            // Microphone Button
            microphoneButton
            
            // Keyboard option (Human → Cat only)
            if store.mode == .humanToCat && store.recordingState == .idle {
                Button {
                    store.send(.showKeyboardTapped)
                } label: {
                    Label("Type Instead", systemImage: "keyboard")
                        .font(.appBody())
                        .foregroundStyle(Color.appAccent)
                }
                .padding(.top, Spacing.md)
            }
        }
        .padding(.horizontal, Spacing.lg)
    }
    
    // MARK: - Microphone Button
    
    private var microphoneButton: some View {
        Button {
            switch store.recordingState {
            case .idle:
                store.send(.microphoneTapped)
            case .recording:
                if store.mode == .catToHuman {
                    store.send(.stopClassifying)
                } else {
                    store.send(.stopRecording)
                }
            case .processing:
                break
            }
        } label: {
            ZStack {
                // Outer ring
                Circle()
                    .fill(micButtonGradient)
                    .frame(width: 120, height: 120)
                
                // Inner circle
                Circle()
                    .fill(Color.white)
                    .frame(width: 100, height: 100)
                
                // Icon
                Image(systemName: microphoneIcon)
                    .font(.system(size: 40, weight: .medium))
                    .foregroundStyle(micIconColor)
            }
        }
        .buttonStyle(BouncyButtonStyle())
        .disabled(store.recordingState == .processing)
    }
    
    private var microphoneIcon: String {
        switch store.recordingState {
        case .idle:
            return store.mode == .humanToCat ? "mic.fill" : "waveform"
        case .recording:
            return "stop.fill"
        case .processing:
            return "hourglass"
        }
    }
    
    private var micIconColor: Color {
        switch store.recordingState {
        case .idle:
            return store.mode == .humanToCat ? Color.appAccent : Color.appCatMode
        case .recording:
            return .red
        case .processing:
            return .gray
        }
    }
    
    private var micButtonGradient: LinearGradient {
        let colors: [Color] = store.mode == .humanToCat
            ? [Color.appAccent, Color.appAccent.opacity(0.7)]
            : [Color.appCatMode, Color.appCatMode.opacity(0.7)]
        
        return LinearGradient(
            colors: colors,
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }
    
    // MARK: - Processing View
    
    private var processingView: some View {
        VStack(spacing: Spacing.md) {
            ProgressView()
                .scaleEffect(1.5)
            
            Text(processingSteps[min(store.processingStep, processingSteps.count - 1)])
                .font(.appBody())
                .foregroundStyle(Color.appTextSecondary)
                .animation(.easeInOut, value: store.processingStep)
        }
        .padding(.vertical, Spacing.lg)
    }
    
    // MARK: - Emotion Indicator
    
    private func emotionIndicator(_ emotion: DetailedEmotion) -> some View {
        VStack(spacing: Spacing.sm) {
            Text(emotion.emoji)
                .font(.system(size: 48))
            
            Text(emotion.title)
                .font(.appTitle3)
                .foregroundStyle(Color.appTextPrimary)
            
            Text(emotion.subtitle)
                .font(.appCaption())
                .foregroundStyle(Color.appTextSecondary)
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: CornerRadius.lg)
                .fill(Color.appCardBackground)
                .shadow(color: .black.opacity(0.1), radius: 10)
        )
        .transition(.scale.combined(with: .opacity))
    }
    
    // MARK: - Keyboard Input View
    
    private var keyboardInputView: some View {
        VStack(spacing: Spacing.lg) {
            Text("Type Your Message")
                .font(.appTitle2)
                .foregroundStyle(Color.appTextPrimary)
            
            TextField("What do you want to say?", text: Binding(
                get: { store.textInput },
                set: { store.send(.textInputChanged($0)) }
            ), axis: .vertical)
            .textFieldStyle(.plain)
            .font(.appBody())
            .padding()
            .background(
                RoundedRectangle(cornerRadius: CornerRadius.medium)
                    .fill(Color.appCardBackground)
            )
            .focused($isInputFocused)
            .lineLimit(3...6)
            
            HStack(spacing: Spacing.md) {
                Button {
                    store.send(.hideKeyboard)
                } label: {
                    Text("Cancel")
                        .font(.appSubtitle())
                        .foregroundStyle(Color.appTextSecondary)
                        .padding(.horizontal, Spacing.lg)
                        .padding(.vertical, Spacing.md)
                        .background(
                            Capsule()
                                .stroke(Color.appTextSecondary.opacity(0.3), lineWidth: 1)
                        )
                }
                
                Button {
                    isInputFocused = false
                    store.send(.translateTextTapped)
                } label: {
                    Text("Translate")
                        .font(.appSubtitle())
                        .foregroundStyle(.white)
                        .padding(.horizontal, Spacing.xl)
                        .padding(.vertical, Spacing.md)
                        .background(
                            Capsule()
                                .fill(Color.appAccent)
                        )
                }
                .disabled(store.textInput.isEmpty)
            }
        }
        .padding(.vertical, Spacing.xl)
    }
    
    // MARK: - Result View
    
    private func resultView(_ result: TranslationResult) -> some View {
        VStack(spacing: Spacing.lg) {
            // Emotion badge
            HStack {
                Text(result.emotion.emoji)
                    .font(.system(size: 24))
                Text(result.emotion.displayName)
                    .font(.appSubtitle())
                    .foregroundStyle(Color.appTextPrimary)
            }
            .padding(.horizontal, Spacing.lg)
            .padding(.vertical, Spacing.sm)
            .background(
                Capsule()
                    .fill(Color.appCardBackground)
            )
            
            // Translation text
            Text(result.text)
                .font(.appSectionTitle())
                .foregroundStyle(Color.appTextPrimary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, Spacing.lg)
            
            // Confidence
            if result.confidence > 0 {
                Text("\(Int(result.confidence * 100))% confidence")
                    .font(.appCaption())
                    .foregroundStyle(Color.appTextSecondary)
            }
            
            // Play button
            Button {
                if store.isPlayingResult {
                    store.send(.stopPlaying)
                } else {
                    store.send(.playResultTapped)
                }
            } label: {
                HStack {
                    Image(systemName: store.isPlayingResult ? "stop.fill" : "play.fill")
                    Text(store.isPlayingResult ? "Stop" : "Play Sound")
                }
                .font(.appSubtitle())
                .foregroundStyle(.white)
                .padding(.horizontal, Spacing.xl)
                .padding(.vertical, Spacing.md)
                .background(
                    Capsule()
                        .fill(Color.appAccent)
                )
            }
            .buttonStyle(BouncyButtonStyle())
            
            // New translation button
            Button {
                store.send(.newTranslation)
            } label: {
                Text("New Translation")
                    .font(.appSubtitle())
                    .foregroundStyle(Color.appAccent)
            }
            .padding(.top, Spacing.sm)
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: CornerRadius.xl)
                .fill(Color.appCardBackground)
                .shadow(color: .black.opacity(0.1), radius: 20)
        )
        .padding(.horizontal, Spacing.lg)
    }
}

// MARK: - Waveform View

struct WaveformView: View {
    let levels: [Float]
    var color: Color = .appAccent
    
    var body: some View {
        GeometryReader { geometry in
            HStack(spacing: 3) {
                ForEach(0..<min(30, levels.count), id: \.self) { index in
                    let normalizedIndex = levels.count > 30 
                        ? levels.count - 30 + index 
                        : index
                    let level = normalizedIndex < levels.count ? levels[normalizedIndex] : 0
                    
                    RoundedRectangle(cornerRadius: 2)
                        .fill(color)
                        .frame(width: 4, height: max(4, CGFloat(level) * geometry.size.height))
                        .animation(.easeInOut(duration: 0.1), value: level)
                }
            }
            .frame(maxWidth: .infinity)
        }
    }
}

// MARK: - Preview

#Preview {
    TranslatorView(
        store: Store(initialState: TranslatorFeature.State()) {
            TranslatorFeature()
        }
    )
}
