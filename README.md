# 🐱 Catify Demo

**AI Cat Translator & Soundboard** — iOS app showcasing TCA architecture, SwiftUI, and CoreML integration.

The full app will be published here after the review proccess: https://apps.apple.com/app/id/6757395495

Functionality: Human -> Cat, Cat -> Human, knn vectors for personalized translations, CoreML pre-trained model, customizable drag&drop soundboard with Apple Watch remote control, History, CatsList, Onboarding, Paywall, RevenueCat, AdMob, SwiftData, iCloud sync

Full app screenshots (iPhone + Apple Watch): 

<p align="center">
  <img src="screenshots/screenshot-1.png" width="220" alt="Translator - Human to Cat">
  <img src="screenshots/screenshot-2.png" width="220" alt="Translator - Cat to Human">
  <img src="screenshots/screenshot-3.png" width="220" alt="Soundboard">
  <img src="screenshots/screenshot-watch.png" width="110" alt="Apple Watch">
</p>

---

Simplified version for demo only: 

## ✨ Features

- 🎤 **Translator** — Human↔Cat bidirectional translation
- 🎵 **Soundboard** — 19 cat sounds in 6 emotion categories
- 📱 **Watch App** — Quick access on Apple Watch

## 🛠 Tech Stack

| Technology | Usage |
|------------|-------|
| **SwiftUI** | Modern declarative UI (iOS 17+) |
| **TCA** | The Composable Architecture for state management |
| **CoreML** | Cat sound classification (CatSoundClassifier) |
| **AVFoundation** | Audio recording & playback |
| **SwiftData** | Local data persistence |

## 📁 Project Structure

```
Catify/
├── CatifyApp.swift              # App entry point
├── DesignSystem/                # Colors, Fonts, Spacing, Components
├── Core/
│   ├── Models/                  # Cat, Emotions, Records
│   └── Clients/                 # Audio, Haptics, PhraseBank, ML
├── Features/
│   ├── App/                     # Root navigation (Tab Bar)
│   ├── Translator/              # TCA Feature + SwiftUI View
│   └── Soundboard/              # TCA Feature + SwiftUI View
└── Resources/
    └── PhraseBank.json          # Emotion phrases database
```

## 🚀 Getting Started

```bash
# Clone the repository
git clone https://github.com/YOUR_USERNAME/catify-demo.git

# Open in Xcode
open Catify.xcodeproj

# Build & Run
# Select iPhone 17 Pro Max simulator and press ⌘R
```

**Requirements:**
- Xcode 16.0+
- iOS 17.0+
- Swift 5.9+

---

## 📄 License & Usage

This repository is a **demo version** of a commercial application created for portfolio and educational purposes only.

**Copyright © 2026 Eduard Koblyk. All Rights Reserved.**

You may view the code for evaluation purposes. However, you may **not**:
- Use this code for commercial purposes
- Distribute, modify, or sublicense the source code
- Use the assets (sounds, images) provided in this repository
