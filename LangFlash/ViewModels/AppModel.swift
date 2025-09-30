import Foundation
import AVFoundation
import UserNotifications

/// Main app model managing all application state and data persistence
@MainActor
class AppModel: ObservableObject {
    
    // MARK: - Published Properties
    @Published var languageDecks: [LanguageDeck] = []
    @Published var cardProgress: [UUID: CardProgress] = [:]
    @Published var userStats = UserStats()
    @Published var selectedDeck: LanguageDeck?
    @Published var isFirstLaunch = true
    
    // MARK: - Settings
    @Published var audioEnabled = true
    @Published var speechRate: Float = 0.5
    @Published var sessionLength = 10
    @Published var dailyGoal = 10
    
    // MARK: - Audio
    private let speechSynthesizer = AVSpeechSynthesizer()
    
    // MARK: - UserDefaults Keys
    private enum UserDefaultsKeys {
        static let cardProgress = "cardProgress"
        static let userStats = "userStats"
        static let audioEnabled = "audioEnabled"
        static let speechRate = "speechRate"
        static let sessionLength = "sessionLength"
        static let dailyGoal = "dailyGoal"
        static let isFirstLaunch = "isFirstLaunch"
    }
    
    init() {
        loadData()
        setupAudio()
    }
    
    // MARK: - Data Loading & Persistence
    
    /// Load all app data from UserDefaults and initialize decks
    func loadData() {
        languageDecks = VocabularyData.allDecks
        loadCardProgress()
        loadUserStats()
        loadSettings()
        
        // Initialize progress for new cards
        initializeCardProgress()
        
        isFirstLaunch = !UserDefaults.standard.bool(forKey: UserDefaultsKeys.isFirstLaunch)
        if isFirstLaunch {
            UserDefaults.standard.set(true, forKey: UserDefaultsKeys.isFirstLaunch)
        }
    }
    
    /// Initialize progress tracking for cards that don't have progress yet
    private func initializeCardProgress() {
        for deck in languageDecks {
            for card in deck.cards {
                if cardProgress[card.id] == nil {
                    cardProgress[card.id] = CardProgress(cardId: card.id)
                }
            }
        }
        saveCardProgress()
    }
    
    private func loadCardProgress() {
        if let data = UserDefaults.standard.data(forKey: UserDefaultsKeys.cardProgress),
           let progress = try? JSONDecoder().decode([UUID: CardProgress].self, from: data) {
            cardProgress = progress
        }
    }
    
    private func saveCardProgress() {
        if let data = try? JSONEncoder().encode(cardProgress) {
            UserDefaults.standard.set(data, forKey: UserDefaultsKeys.cardProgress)
        }
    }
    
    private func loadUserStats() {
        if let data = UserDefaults.standard.data(forKey: UserDefaultsKeys.userStats),
           let stats = try? JSONDecoder().decode(UserStats.self, from: data) {
            userStats = stats
        }
    }
    
    private func saveUserStats() {
        if let data = try? JSONEncoder().encode(userStats) {
            UserDefaults.standard.set(data, forKey: UserDefaultsKeys.userStats)
        }
    }
    
    private func loadSettings() {
        audioEnabled = UserDefaults.standard.bool(forKey: UserDefaultsKeys.audioEnabled)
        speechRate = UserDefaults.standard.float(forKey: UserDefaultsKeys.speechRate)
        sessionLength = UserDefaults.standard.integer(forKey: UserDefaultsKeys.sessionLength)
        dailyGoal = UserDefaults.standard.integer(forKey: UserDefaultsKeys.dailyGoal)
        
        // Set defaults if not previously saved
        if speechRate == 0 { speechRate = 0.5 }
        if sessionLength == 0 { sessionLength = 10 }
        if dailyGoal == 0 { dailyGoal = 10 }
    }
    
    private func saveSettings() {
        UserDefaults.standard.set(audioEnabled, forKey: UserDefaultsKeys.audioEnabled)
        UserDefaults.standard.set(speechRate, forKey: UserDefaultsKeys.speechRate)
        UserDefaults.standard.set(sessionLength, forKey: UserDefaultsKeys.sessionLength)
        UserDefaults.standard.set(dailyGoal, forKey: UserDefaultsKeys.dailyGoal)
    }
    
    // MARK: - Audio Setup
    
    private func setupAudio() {
        do {
            try AVAudioSession.sharedInstance().setCategory(.playback, mode: .default)
            try AVAudioSession.sharedInstance().setActive(true)
        } catch {
            print("Failed to setup audio session: \(error)")
        }
    }
    
    // MARK: - Card Progress Management
    
    /// Update card progress based on user rating and save
    func updateCardProgress(cardId: UUID, rating: Int) {
        cardProgress[cardId]?.updateWithRating(rating)
        saveCardProgress()
        updateUserStats()
    }
    
    /// Get cards that are due for review for a specific deck
    func getDueCards(for deck: LanguageDeck) -> [Flashcard] {
        return deck.cards.filter { card in
            guard let progress = cardProgress[card.id] else { return true }
            return progress.isDue
        }
    }
    
    /// Get cards for a study session (mix of due cards and new cards)
    func getStudyCards(for deck: LanguageDeck, count: Int) -> [Flashcard] {
        let dueCards = getDueCards(for: deck)
        let newCards = deck.cards.filter { card in
            guard let progress = cardProgress[card.id] else { return true }
            return progress.reviewCount == 0
        }
        
        // Prioritize due cards, then add new cards
        var studyCards: [Flashcard] = []
        studyCards.append(contentsOf: Array(dueCards.prefix(count * 2 / 3)))
        
        let remainingSlots = count - studyCards.count
        if remainingSlots > 0 {
            studyCards.append(contentsOf: Array(newCards.prefix(remainingSlots)))
        }
        
        // Fill remaining slots with any cards if needed
        if studyCards.count < count {
            let allCards = deck.cards.filter { !studyCards.contains($0) }
            studyCards.append(contentsOf: Array(allCards.shuffled().prefix(count - studyCards.count)))
        }
        
        return Array(studyCards.shuffled().prefix(count))
    }
    
    // MARK: - Statistics
    
    private func updateUserStats() {
        userStats.totalCardsStudied += 1
        
        // Update daily streak
        let today = Calendar.current.startOfDay(for: Date())
        if let lastStudy = userStats.lastStudyDate {
            let lastStudyDay = Calendar.current.startOfDay(for: lastStudy)
            let daysBetween = Calendar.current.dateComponents([.day], from: lastStudyDay, to: today).day ?? 0
            
            if daysBetween == 1 {
                userStats.currentStreak += 1
            } else if daysBetween > 1 {
                userStats.currentStreak = 1
            }
        } else {
            userStats.currentStreak = 1
        }
        
        userStats.lastStudyDate = Date()
        saveUserStats()
    }
    
    /// Get mastery percentage for a specific deck
    func getMasteryPercentage(for deck: LanguageDeck) -> Double {
        let learnedCards = deck.cards.compactMap { cardProgress[$0.id] }.filter { $0.isLearned }.count
        return Double(learnedCards) / Double(deck.cards.count)
    }
    
    /// Get total cards learned across all decks
    func getTotalCardsLearned() -> Int {
        return cardProgress.values.filter { $0.isLearned }.count
    }
    
    // MARK: - Audio Synthesis
    
    /// Speak text using AVSpeechSynthesizer
    func speakText(_ text: String, language: String) {
        guard audioEnabled else { return }
        
        let utterance = AVSpeechUtterance(string: text)
        utterance.rate = speechRate
        
        // Set appropriate voice based on language
        let languageCode = getLanguageCode(for: language)
        utterance.voice = AVSpeechSynthesisVoice(language: languageCode)
        
        speechSynthesizer.speak(utterance)
    }
    
    /// Stop current speech synthesis
    func stopSpeaking() {
        speechSynthesizer.stopSpeaking(at: .immediate)
    }
    
    private func getLanguageCode(for language: String) -> String {
        switch language {
        case "Spanish": return "es-ES"
        case "French": return "fr-FR"
        case "German": return "de-DE"
        case "Italian": return "it-IT"
        case "Chinese": return "zh-CN"
        default: return "en-US"
        }
    }
    
    // MARK: - Settings Management
    
    func updateAudioEnabled(_ enabled: Bool) {
        audioEnabled = enabled
        saveSettings()
        if !enabled {
            stopSpeaking()
        }
    }
    
    func updateSpeechRate(_ rate: Float) {
        speechRate = rate
        saveSettings()
    }
    
    func updateSessionLength(_ length: Int) {
        sessionLength = length
        saveSettings()
    }
    
    func updateDailyGoal(_ goal: Int) {
        dailyGoal = goal
        userStats.dailyGoal = goal
        saveSettings()
        saveUserStats()
    }
    
    // MARK: - Data Reset
    
    /// Reset all progress data
    func resetAllProgress() {
        cardProgress.removeAll()
        userStats = UserStats()
        
        // Reinitialize card progress
        initializeCardProgress()
        
        saveCardProgress()
        saveUserStats()
    }
    
    /// Reset progress for a specific deck
    func resetDeckProgress(_ deck: LanguageDeck) {
        for card in deck.cards {
            cardProgress[card.id] = CardProgress(cardId: card.id)
        }
        saveCardProgress()
    }
}
