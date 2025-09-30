import Foundation

// MARK: - Core Models

/// Represents a single flashcard with front/back content
struct Flashcard: Identifiable, Codable, Hashable {
    let id = UUID()
    let front: String
    let back: String
    let language: String
    let category: String
    
    init(front: String, back: String, language: String, category: String) {
        self.front = front
        self.back = back
        self.language = language
        self.category = category
    }
}

/// Tracks user's progress with a specific card using spaced repetition
struct CardProgress: Codable {
    let cardId: UUID
    var lastReviewed: Date
    var interval: Double // Days until next review
    var easinessFactor: Double // Easiness factor (2.5 default)
    var reviewCount: Int
    var correctCount: Int
    var isLearned: Bool
    
    init(cardId: UUID) {
        self.cardId = cardId
        self.lastReviewed = Date()
        self.interval = 1.0
        self.easinessFactor = 2.5
        self.reviewCount = 0
        self.correctCount = 0
        self.isLearned = false
    }
    
    /// Check if card is due for review
    var isDue: Bool {
        let daysSinceReview = Date().timeIntervalSince(lastReviewed) / 86400 // 24*60*60
        return daysSinceReview >= interval
    }
    
    /// Update progress based on user rating (1=again, 2=hard, 3=good, 4=easy)
    mutating func updateWithRating(_ rating: Int) {
        reviewCount += 1
        lastReviewed = Date()
        
        if rating >= 3 {
            correctCount += 1
        }
        
        // SM-2 algorithm adaptation - broken down for clarity
        let diff = Double(5 - rating)
        let innerCalc = 0.08 + diff * 0.02
        let outerCalc = 0.1 - diff * innerCalc
        easinessFactor = max(1.3, easinessFactor + outerCalc)
        
        switch rating {
        case 1: // Again
            interval = 1.0
        case 2: // Hard
            interval = max(1.0, interval * 1.2)
        case 3: // Good
            interval *= easinessFactor
        case 4: // Easy
            interval *= easinessFactor * 1.3
        default:
            break
        }
        
        // Mark as learned if consistently correct
        if correctCount >= 3 && Double(correctCount) / Double(reviewCount) >= 0.8 {
            isLearned = true
        }
    }
}

/// Language deck containing cards and metadata
struct LanguageDeck: Identifiable, Codable {
    let id = UUID()
    let language: String
    let flagEmoji: String
    let accentColor: String
    let cards: [Flashcard]
    
    var displayName: String {
        return language
    }
}

/// Quiz session configuration and state
struct QuizSession {
    let deck: LanguageDeck
    let cards: [Flashcard]
    var currentIndex: Int = 0
    var score: Int = 0
    var startTime: Date = Date()
    var answers: [QuizAnswer] = []
    
    var isComplete: Bool {
        return currentIndex >= cards.count
    }
    
    var currentCard: Flashcard? {
        guard currentIndex < cards.count else { return nil }
        return cards[currentIndex]
    }
    
    mutating func submitAnswer(_ answer: QuizAnswer) {
        answers.append(answer)
        if answer.isCorrect {
            score += 1
        }
        currentIndex += 1
    }
}

/// Individual quiz answer record
struct QuizAnswer {
    let card: Flashcard
    let selectedAnswer: String
    let correctAnswer: String
    let timeSpent: TimeInterval
    let isCorrect: Bool
}

/// User statistics and progress tracking
struct UserStats: Codable {
    var dailyGoal: Int = 10
    var currentStreak: Int = 0
    var lastStudyDate: Date?
    var totalCardsStudied: Int = 0
    var totalTimeSpent: TimeInterval = 0
    var languageProgress: [String: LanguageProgress] = [:]
    
    struct LanguageProgress: Codable {
        var cardsLearned: Int = 0
        var totalReviews: Int = 0
        var averageScore: Double = 0.0
        var lastStudied: Date?
    }
}
