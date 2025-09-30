# LangFlash - Offline Language Learning App

<div align="center">
  <img src="https://img.shields.io/badge/iOS-17.0+-blue.svg" alt="iOS 17.0+"/>
  <img src="https://img.shields.io/badge/Swift-5.9+-orange.svg" alt="Swift 5.9+"/>
  <img src="https://img.shields.io/badge/SwiftUI-Yes-green.svg" alt="SwiftUI"/>
  <img src="https://img.shields.io/badge/License-MIT-blue.svg" alt="MIT License"/>
</div>

## 📖 Overview

LangFlash is a comprehensive offline language learning app that helps users master vocabulary in 5 languages through interactive flashcards and intelligent spaced repetition. Built entirely with native iOS frameworks, the app requires no internet connection and keeps all data locally on the device.

### 🌟 Key Features

- **500 Essential Words**: 100 carefully curated vocabulary words for each of 5 languages
- **5 Supported Languages**: Spanish, French, German, Italian, and Chinese (Mandarin)
- **Smart Spaced Repetition**: Ebbinghaus-inspired algorithm optimizes learning retention
- **Dual Study Modes**: Flashcards and multiple-choice quizzes
- **Audio Pronunciation**: Native TTS voices for all languages
- **Comprehensive Progress Tracking**: Detailed statistics and learning analytics
- **Gamification**: Daily goals, streaks, and achievement badges
- **100% Offline**: No network required, complete privacy protection
- **Universal Design**: Optimized for iPhone and iPad with full accessibility support

## 🏗️ Architecture

### Tech Stack
- **Framework**: SwiftUI for modern, responsive UI
- **Language**: Swift 5.9+
- **Minimum iOS**: 17.0+
- **Architecture**: MVVM (Model-View-ViewModel)
- **Data Persistence**: UserDefaults with JSON serialization
- **Audio**: AVSpeechSynthesizer for text-to-speech
- **State Management**: @Observable and ObservableObject

### Project Structure

```
LangFlash/
├── LangFlash.xcodeproj/          # Xcode project file
├── LangFlash/                    # Main source directory
│   ├── LangFlashApp.swift        # App entry point
│   ├── ContentView.swift         # Main tab view container
│   ├── Info.plist               # App configuration
│   ├── Assets.xcassets/         # App icons and colors
│   ├── Models/                  # Data models
│   │   ├── FlashcardModels.swift # Core data structures
│   │   └── VocabularyData.swift  # Hardcoded vocabulary (500 words)
│   ├── ViewModels/              # Business logic
│   │   └── AppModel.swift        # Main app state manager
│   └── Views/                   # SwiftUI views
│       ├── HomeView.swift        # Dashboard and deck selection
│       ├── DeckSelectionView.swift # Study mode selection
│       ├── FlashcardView.swift   # Main study interface
│       ├── ResultsView.swift     # Session results and scoring
│       ├── ProgressView.swift    # Statistics and charts
│       └── SettingsView.swift    # App preferences
├── README.md                    # This file
├── DEPLOYMENT.md               # App Store deployment guide
└── PRIVACY.md                  # Privacy policy
```

## 🚀 Getting Started

### Prerequisites
- Xcode 15.0 or later
- iOS 17.0+ device or simulator
- Apple Developer account (for device testing)

### Installation

1. **Clone the Repository**
   ```bash
   git clone https://github.com/yourusername/langflash.git
   cd langflash
   ```

2. **Open in Xcode**
   ```bash
   open LangFlash.xcodeproj
   ```

3. **Build and Run**
   - Select your target device or simulator
   - Press `Cmd+R` to build and run
   - The app will launch with sample data pre-loaded

### First Launch Experience

On first launch, the app will:
1. Initialize 500 flashcards across 5 languages
2. Set up default user preferences
3. Display the welcome screen with language selection
4. Create initial progress tracking data

## 📚 Core Features Deep Dive

### Spaced Repetition Algorithm

The app implements a simplified SM-2 (SuperMemo 2) algorithm:

```swift
// Interval calculation based on performance
switch rating {
case 1: // Again - reset interval
    interval = 1.0
case 2: // Hard - slight increase
    interval = max(1.0, interval * 1.2)
case 3: // Good - normal progression
    interval *= easinessFactor
case 4: // Easy - accelerated progression
    interval *= easinessFactor * 1.3
}
```

### Language Support

| Language | Words | Categories | Native Audio |
|----------|-------|------------|--------------|
| Spanish 🇪🇸 | 100 | 8 | ✅ |
| French 🇫🇷 | 100 | 8 | ✅ |
| German 🇩🇪 | 100 | 8 | ✅ |
| Italian 🇮🇹 | 100 | 8 | ✅ |
| Chinese 🇨🇳 | 100 | 8 | ✅ |

**Categories per language:**
- Greetings & Basic Phrases (20 words)
- Family & People (15 words)
- Numbers (10 words)
- Colors (10 words)
- Food & Drink (15 words)
- Time & Days (10 words)
- Common Verbs (10 words)
- Common Objects (10 words)

### Study Modes

1. **Flashcard Mode**
   - Tap to flip cards
   - Audio pronunciation on demand
   - Self-assessment rating (Again/Hard/Good/Easy)
   - Visual flip animations

2. **Quiz Mode**
   - Multiple choice questions (4 options)
   - 30-second timer per question
   - Instant feedback with correct answers
   - Score tracking and accuracy metrics

### Progress Tracking

- **Daily Statistics**: Cards studied, time spent, accuracy
- **Streak Tracking**: Consecutive study days
- **Mastery Levels**: Per-card learning status
- **Performance Analytics**: Category-wise accuracy, weak areas
- **Visual Charts**: Progress over time (iOS 16+ with Swift Charts)

## ⚙️ Configuration

### Settings Options

- **Session Length**: 5-25 cards per session
- **Daily Goal**: 5-50 cards target
- **Audio Settings**: Enable/disable pronunciation, speech rate
- **Study Preferences**: Default study mode, review intervals

### Customization

To modify vocabulary or add new languages:

1. Edit `VocabularyData.swift`
2. Add new `LanguageDeck` with flashcards
3. Update audio language codes in `AppModel.swift`
4. Test with new content

## 🧪 Testing

### Manual Testing Checklist

- [ ] First launch setup and data initialization
- [ ] Flashcard flip animations and audio playback
- [ ] Quiz mode with multiple choice selection
- [ ] Progress saving and restoration
- [ ] Settings persistence across app launches
- [ ] iPad layout and orientation support
- [ ] VoiceOver accessibility
- [ ] Low memory and background handling

### Automated Testing

```swift
// Example unit test for spaced repetition
func testSpacedRepetitionInterval() {
    var progress = CardProgress(cardId: UUID())
    progress.updateWithRating(4) // Easy
    XCTAssertGreaterThan(progress.interval, 1.0)
}
```

## 📱 Device Support

### iPhone
- iPhone 12 and later (recommended)
- iPhone X series and iPhone 11 series (compatible)
- All screen sizes with adaptive layouts

### iPad
- iPad (9th generation) and later
- iPad Pro all sizes
- iPad Air (4th generation) and later
- iPad mini (6th generation) and later

### Accessibility
- VoiceOver support for all interactive elements
- Dynamic Type for text scaling
- High contrast color themes
- Large touch targets (44pt minimum)
- Voice Control compatibility

## 🔒 Privacy & Security

### Data Handling
- **Local Storage Only**: All user data stored in UserDefaults
- **No Analytics**: No usage tracking or data collection
- **No Network**: Completely offline operation
- **Encryption**: iOS handles data encryption at rest

### Privacy Policy Summary
- No personal information collected
- No data shared with third parties
- No advertising or tracking
- User controls all data through settings

## 📦 Deployment

### App Store Preparation

1. **Code Signing Setup**
   ```bash
   # Set development team in project settings
   DEVELOPMENT_TEAM = "YOUR_TEAM_ID"
   PRODUCT_BUNDLE_IDENTIFIER = "com.yourcompany.langflash"
   ```

2. **Asset Requirements**
   - App Icon: 1024x1024 PNG (already configured)
   - Screenshots: iPhone and iPad versions
   - App Store description and keywords

3. **Build Archive**
   ```bash
   # In Xcode: Product > Archive
   # Upload to App Store Connect via Organizer
   ```

### App Store Metadata

**Title**: LangFlash - Offline Vocab Builder
**Subtitle**: Flashcards & Quizzes in 5 Languages
**Category**: Education
**Age Rating**: 4+ (Educational content)

**Keywords**: offline, flashcards, language learning, vocabulary, Spanish, French, German, Italian, Chinese, spaced repetition, education

See `DEPLOYMENT.md` for detailed submission instructions.

## 🤝 Contributing

### Development Setup

1. Fork the repository
2. Create feature branch: `git checkout -b feature/amazing-feature`
3. Follow Swift style guidelines
4. Add tests for new functionality
5. Submit pull request with detailed description

### Code Style

- Follow Apple's Swift API Design Guidelines
- Use SwiftUI best practices
- Document public APIs with Swift DocC
- Maintain MVVM architecture patterns

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 🙏 Acknowledgments

- Apple's Human Interface Guidelines for UI/UX inspiration
- SuperMemo algorithm research for spaced repetition
- Community feedback from language learning enthusiasts
- iOS development community for SwiftUI best practices

## 📞 Support

- **Documentation**: Check this README and inline code comments
- **Issues**: Use GitHub Issues for bug reports
- **Questions**: Open GitHub Discussions for general questions
- **Feature Requests**: Submit via GitHub Issues with enhancement label

---

**Built with ❤️ using SwiftUI and Swift**

*Master words offline, anytime, anywhere.*
