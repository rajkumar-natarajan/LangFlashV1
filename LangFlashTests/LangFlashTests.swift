import XCTest
@testable import LangFlash

final class LangFlashTests: XCTestCase {
    
    var appModel: AppModel!
    
    override func setUpWithError() throws {
        appModel = AppModel()
    }
    
    override func tearDownWithError() throws {
        appModel = nil
    }
    
    // MARK: - Vocabulary Data Tests
    
    func testVocabularyDataStructure() throws {
        // Test that we have all 5 language decks
        XCTAssertEqual(VocabularyData.allDecks.count, 5, "Should have exactly 5 language decks")
        
        // Test that each deck has 100 cards
        for deck in VocabularyData.allDecks {
            XCTAssertEqual(deck.cards.count, 100, "\(deck.language) deck should have 100 cards")
        }
        
        // Test that all languages are represented
        let languages = Set(VocabularyData.allDecks.map { $0.language })
        let expectedLanguages = Set(["Spanish", "French", "German", "Italian", "Chinese"])
        XCTAssertEqual(languages, expectedLanguages, "Should have all expected languages")
    }
    
    func testFlashcardStructure() throws {
        let spanishDeck = VocabularyData.spanishDeck
        let firstCard = spanishDeck.cards.first!
        
        // Test that flashcards have required fields
        XCTAssertFalse(firstCard.front.isEmpty, "Flashcard front should not be empty")
        XCTAssertFalse(firstCard.back.isEmpty, "Flashcard back should not be empty")
        XCTAssertFalse(firstCard.language.isEmpty, "Flashcard language should not be empty")
        XCTAssertFalse(firstCard.category.isEmpty, "Flashcard category should not be empty")
        
        // Test that all cards have unique IDs
        let cardIds = Set(spanishDeck.cards.map { $0.id })
        XCTAssertEqual(cardIds.count, spanishDeck.cards.count, "All cards should have unique IDs")
    }
    
    // MARK: - Spaced Repetition Tests
    
    func testCardProgressInitialization() throws {
        let cardId = UUID()
        let progress = CardProgress(cardId: cardId)
        
        XCTAssertEqual(progress.cardId, cardId, "Card ID should match")
        XCTAssertEqual(progress.interval, 1.0, "Initial interval should be 1 day")
        XCTAssertEqual(progress.easinessFactor, 2.5, "Initial easiness factor should be 2.5")
        XCTAssertEqual(progress.reviewCount, 0, "Initial review count should be 0")
        XCTAssertEqual(progress.correctCount, 0, "Initial correct count should be 0")
        XCTAssertFalse(progress.isLearned, "Card should not be learned initially")
    }
    
    func testSpacedRepetitionAlgorithm() throws {
        var progress = CardProgress(cardId: UUID())
        
        // Test "Again" rating (1)
        progress.updateWithRating(1)
        XCTAssertEqual(progress.interval, 1.0, "Again rating should reset interval to 1")
        XCTAssertEqual(progress.reviewCount, 1, "Review count should increase")
        XCTAssertEqual(progress.correctCount, 0, "Correct count should remain 0 for wrong answer")
        
        // Test "Hard" rating (2)
        progress = CardProgress(cardId: UUID())
        progress.interval = 2.0
        progress.updateWithRating(2)
        XCTAssertGreaterThan(progress.interval, 2.0, "Hard rating should increase interval slightly")
        
        // Test "Good" rating (3)
        progress = CardProgress(cardId: UUID())
        progress.interval = 2.0
        progress.updateWithRating(3)
        XCTAssertGreaterThan(progress.interval, 2.0 * 2.5, "Good rating should multiply by easiness factor")
        XCTAssertEqual(progress.correctCount, 1, "Correct count should increase for good answer")
        
        // Test "Easy" rating (4)
        progress = CardProgress(cardId: UUID())
        progress.interval = 2.0
        progress.updateWithRating(4)
        XCTAssertGreaterThan(progress.interval, 2.0 * 2.5 * 1.3, "Easy rating should have bonus multiplier")
    }
    
    func testCardLearningStatus() throws {
        var progress = CardProgress(cardId: UUID())
        
        // Simulate multiple correct answers
        for _ in 0..<3 {
            progress.updateWithRating(3) // Good rating
        }
        
        // Should be marked as learned after 3 correct answers with good accuracy
        XCTAssertTrue(progress.isLearned, "Card should be learned after consistent correct answers")
    }
    
    func testDueCardCalculation() throws {
        let progress = CardProgress(cardId: UUID())
        
        // New card should be due
        XCTAssertTrue(progress.isDue, "New card should be due for review")
        
        // Simulate updating card with future due date
        var futureProgress = progress
        futureProgress.lastReviewed = Date()
        futureProgress.interval = 7.0 // 7 days
        
        // Should not be due immediately after review
        XCTAssertFalse(futureProgress.isDue, "Card with future due date should not be due")
    }
    
    // MARK: - App Model Tests
    
    func testAppModelInitialization() throws {
        XCTAssertEqual(appModel.languageDecks.count, 5, "App model should load all language decks")
        XCTAssertTrue(appModel.audioEnabled, "Audio should be enabled by default")
        XCTAssertEqual(appModel.sessionLength, 10, "Default session length should be 10")
        XCTAssertEqual(appModel.dailyGoal, 10, "Default daily goal should be 10")
    }
    
    func testCardProgressInitializationInAppModel() throws {
        // App model should initialize progress for all cards
        let totalCards = appModel.languageDecks.reduce(0) { $0 + $1.cards.count }
        XCTAssertEqual(appModel.cardProgress.count, totalCards, "Should have progress for all cards")
    }
    
    func testGetStudyCards() throws {
        let spanishDeck = VocabularyData.spanishDeck
        let studyCards = appModel.getStudyCards(for: spanishDeck, count: 10)
        
        XCTAssertEqual(studyCards.count, 10, "Should return exactly 10 study cards")
        
        // Test with count larger than available cards
        let allCards = appModel.getStudyCards(for: spanishDeck, count: 200)
        XCTAssertLessEqual(allCards.count, spanishDeck.cards.count, "Should not return more cards than available")
    }
    
    func testMasteryPercentageCalculation() throws {
        let spanishDeck = VocabularyData.spanishDeck
        
        // Initially, mastery should be 0%
        let initialMastery = appModel.getMasteryPercentage(for: spanishDeck)
        XCTAssertEqual(initialMastery, 0.0, "Initial mastery should be 0%")
        
        // Mark some cards as learned
        let firstFewCards = Array(spanishDeck.cards.prefix(10))
        for card in firstFewCards {
            var progress = appModel.cardProgress[card.id]!
            for _ in 0..<3 {
                progress.updateWithRating(3)
            }
            appModel.cardProgress[card.id] = progress
        }
        
        let masteryAfterLearning = appModel.getMasteryPercentage(for: spanishDeck)
        XCTAssertGreaterThan(masteryAfterLearning, 0.0, "Mastery should increase after learning cards")
        XCTAssertLessEqual(masteryAfterLearning, 1.0, "Mastery should not exceed 100%")
    }
    
    // MARK: - User Statistics Tests
    
    func testUserStatsInitialization() throws {
        let stats = UserStats()
        
        XCTAssertEqual(stats.dailyGoal, 10, "Default daily goal should be 10")
        XCTAssertEqual(stats.currentStreak, 0, "Initial streak should be 0")
        XCTAssertEqual(stats.totalCardsStudied, 0, "Initial cards studied should be 0")
        XCTAssertEqual(stats.totalTimeSpent, 0, "Initial time spent should be 0")
        XCTAssertNil(stats.lastStudyDate, "Initial last study date should be nil")
    }
    
    func testStreakCalculation() throws {
        // Test streak increment (would need to modify AppModel to test properly)
        // This is a simplified test of the concept
        let cardId = UUID()
        appModel.updateCardProgress(cardId: cardId, rating: 3)
        
        XCTAssertGreaterThan(appModel.userStats.totalCardsStudied, 0, "Total cards studied should increase")
        XCTAssertNotNil(appModel.userStats.lastStudyDate, "Last study date should be set")
    }
    
    // MARK: - Data Persistence Tests
    
    func testDataPersistence() throws {
        // This would require testing UserDefaults functionality
        // In a real implementation, you'd test save/load cycles
        
        let originalSessionLength = appModel.sessionLength
        appModel.updateSessionLength(15)
        
        XCTAssertEqual(appModel.sessionLength, 15, "Session length should be updated")
        
        // In a real test, you'd recreate the AppModel and verify persistence
        // For now, just verify the update worked
        XCTAssertNotEqual(appModel.sessionLength, originalSessionLength, "Session length should have changed")
    }
    
    // MARK: - Quiz Generation Tests
    
    func testQuizOptionGeneration() throws {
        let spanishDeck = VocabularyData.spanishDeck
        let testCard = spanishDeck.cards.first!
        
        // Get cards from same category for quiz options
        let sameCategory = spanishDeck.cards.filter { $0.category == testCard.category }
        XCTAssertGreaterThan(sameCategory.count, 1, "Should have multiple cards in same category for quiz options")
        
        // Verify unique answers for quiz
        let answers = Set(sameCategory.map { $0.back })
        XCTAssertGreaterThan(answers.count, 3, "Should have enough unique answers for quiz options")
    }
    
    // MARK: - Performance Tests
    
    func testVocabularyLoadingPerformance() throws {
        measure {
            _ = VocabularyData.allDecks
        }
    }
    
    func testAppModelInitializationPerformance() throws {
        measure {
            let testModel = AppModel()
            testModel.loadData()
        }
    }
    
    // MARK: - Edge Cases
    
    func testEmptyDataHandling() throws {
        // Test with empty progress data
        let emptyDeck = LanguageDeck(
            language: "Test",
            flagEmoji: "🧪",
            accentColor: "blue",
            cards: []
        )
        
        let dueCards = appModel.getDueCards(for: emptyDeck)
        XCTAssertEqual(dueCards.count, 0, "Empty deck should have no due cards")
        
        let studyCards = appModel.getStudyCards(for: emptyDeck, count: 5)
        XCTAssertEqual(studyCards.count, 0, "Empty deck should provide no study cards")
        
        let mastery = appModel.getMasteryPercentage(for: emptyDeck)
        XCTAssertEqual(mastery, 0.0, "Empty deck should have 0% mastery")
    }
    
    func testBoundaryValues() throws {
        var progress = CardProgress(cardId: UUID())
        
        // Test minimum easiness factor
        for _ in 0..<10 {
            progress.updateWithRating(1) // Multiple "again" ratings
        }
        XCTAssertGreaterThanOrEqual(progress.easinessFactor, 1.3, "Easiness factor should not go below 1.3")
        
        // Test maximum rating
        progress.updateWithRating(5) // Invalid rating
        // Should handle gracefully without crashing
    }
    
    // MARK: - Category Distribution Tests
    
    func testCategoryDistribution() throws {
        for deck in VocabularyData.allDecks {
            let categories = Set(deck.cards.map { $0.category })
            XCTAssertGreaterThanOrEqual(categories.count, 8, "\(deck.language) should have at least 8 categories")
            
            // Test that each category has reasonable number of cards
            for category in categories {
                let cardsInCategory = deck.cards.filter { $0.category == category }
                XCTAssertGreaterThan(cardsInCategory.count, 0, "Category \(category) should have cards")
                XCTAssertLessEqual(cardsInCategory.count, 25, "Category \(category) should not have too many cards")
            }
        }
    }
    
    // MARK: - Localization Tests
    
    func testLanguageCodeMapping() throws {
        // Test that all supported languages have proper language codes
        let supportedLanguages = ["Spanish", "French", "German", "Italian", "Chinese"]
        
        for language in supportedLanguages {
            // This would test the getLanguageCode method if it were accessible
            // For now, just verify the languages exist in our data
            let deck = VocabularyData.allDecks.first { $0.language == language }
            XCTAssertNotNil(deck, "Should have deck for \(language)")
        }
    }
}

// MARK: - Model Tests

final class FlashcardModelTests: XCTestCase {
    
    func testFlashcardEquality() throws {
        let card1 = Flashcard(front: "Hello", back: "Hola", language: "Spanish", category: "Greetings")
        let card2 = Flashcard(front: "Hello", back: "Hola", language: "Spanish", category: "Greetings")
        
        // Cards should be equal based on content, not ID
        XCTAssertEqual(card1.front, card2.front)
        XCTAssertEqual(card1.back, card2.back)
        XCTAssertEqual(card1.language, card2.language)
        XCTAssertEqual(card1.category, card2.category)
        
        // But IDs should be unique
        XCTAssertNotEqual(card1.id, card2.id)
    }
    
    func testLanguageDeckProperties() throws {
        let deck = VocabularyData.spanishDeck
        
        XCTAssertEqual(deck.language, "Spanish")
        XCTAssertEqual(deck.flagEmoji, "🇪🇸")
        XCTAssertEqual(deck.accentColor, "red")
        XCTAssertEqual(deck.displayName, "Spanish")
        XCTAssertEqual(deck.cards.count, 100)
    }
    
    func testCardProgressCodable() throws {
        let originalProgress = CardProgress(cardId: UUID())
        
        // Test encoding
        let encoder = JSONEncoder()
        let data = try encoder.encode(originalProgress)
        
        // Test decoding
        let decoder = JSONDecoder()
        let decodedProgress = try decoder.decode(CardProgress.self, from: data)
        
        XCTAssertEqual(originalProgress.cardId, decodedProgress.cardId)
        XCTAssertEqual(originalProgress.interval, decodedProgress.interval, accuracy: 0.001)
        XCTAssertEqual(originalProgress.easinessFactor, decodedProgress.easinessFactor, accuracy: 0.001)
        XCTAssertEqual(originalProgress.reviewCount, decodedProgress.reviewCount)
        XCTAssertEqual(originalProgress.correctCount, decodedProgress.correctCount)
        XCTAssertEqual(originalProgress.isLearned, decodedProgress.isLearned)
    }
}
