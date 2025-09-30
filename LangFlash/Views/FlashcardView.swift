import SwiftUI

enum StudyMode {
    case flashcards
    case quiz
}

struct FlashcardView: View {
    let deck: LanguageDeck
    let studyMode: StudyMode
    
    @EnvironmentObject var appModel: AppModel
    @Environment(\.dismiss) private var dismiss
    
    @State private var studyCards: [Flashcard] = []
    @State private var currentIndex = 0
    @State private var isFlipped = false
    @State private var showingResults = false
    @State private var sessionStartTime = Date()
    @State private var cardAnswers: [CardAnswer] = []
    
    // Quiz mode specific
    @State private var quizOptions: [String] = []
    @State private var selectedAnswer: String?
    @State private var showingAnswer = false
    @State private var timeRemaining = 30
    @State private var timer: Timer?
    
    var body: some View {
        NavigationView {
            GeometryReader { geometry in
                VStack(spacing: 0) {
                    // Progress bar
                    progressBar
                    
                    // Timer (for quiz mode)
                    if studyMode == .quiz && !showingResults {
                        timerBar
                    }
                    
                    if showingResults {
                        // Results view
                        ResultsView(
                            deck: deck,
                            answers: cardAnswers,
                            studyMode: studyMode,
                            sessionTime: Date().timeIntervalSince(sessionStartTime)
                        ) {
                            dismiss()
                        }
                    } else {
                        // Study content
                        studyContent(geometry: geometry)
                    }
                }
            }
            .navigationBarHidden(true)
            .onAppear {
                setupStudySession()
            }
            .onDisappear {
                timer?.invalidate()
            }
        }
    }
    
    private var progressBar: some View {
        VStack(spacing: 8) {
            HStack {
                Button("Exit") {
                    dismiss()
                }
                .foregroundColor(.blue)
                
                Spacer()
                
                Text("\(currentIndex + 1) / \(studyCards.count)")
                    .font(.headline)
                    .fontWeight(.semibold)
            }
            .padding(.horizontal)
            
            SwiftUI.ProgressView(value: Double(currentIndex), total: Double(studyCards.count))
                .progressViewStyle(LinearProgressViewStyle(tint: .blue))
                .scaleEffect(x: 1, y: 2, anchor: .center)
        }
        .padding(.top)
    }
    
    private var timerBar: some View {
        HStack {
            Image(systemName: "timer")
                .foregroundColor(.orange)
            
            Text("\(timeRemaining)s")
                .font(.headline)
                .fontWeight(.semibold)
                .foregroundColor(.orange)
            
            Spacer()
            
            SwiftUI.ProgressView(value: Double(30 - timeRemaining), total: 30.0)
                .progressViewStyle(LinearProgressViewStyle(tint: .orange))
                .frame(width: 100)
        }
        .padding(.horizontal)
        .padding(.vertical, 8)
    }
    
    private func studyContent(geometry: GeometryProxy) -> some View {
        VStack(spacing: 30) {
            Spacer()
            
            if currentIndex < studyCards.count {
                let card = studyCards[currentIndex]
                
                if studyMode == .flashcards {
                    flashcardContent(card: card, geometry: geometry)
                } else {
                    quizContent(card: card, geometry: geometry)
                }
            }
            
            Spacer()
            
            // Action buttons
            actionButtons
        }
        .padding()
    }
    
    private func flashcardContent(card: Flashcard, geometry: GeometryProxy) -> some View {
        VStack(spacing: 20) {
            // Main card
            ZStack {
                CardFrontView(text: card.front, language: "English")
                    .opacity(isFlipped ? 0 : 1)
                    .rotation3DEffect(
                        .degrees(isFlipped ? 90 : 0),
                        axis: (x: 0, y: 1, z: 0)
                    )
                
                CardBackView(text: card.back, language: card.language)
                    .opacity(isFlipped ? 1 : 0)
                    .rotation3DEffect(
                        .degrees(isFlipped ? 0 : -90),
                        axis: (x: 0, y: 1, z: 0)
                    )
            }
            .frame(height: min(geometry.size.height * 0.4, 300))
            .onTapGesture {
                withAnimation(.easeInOut(duration: 0.6)) {
                    isFlipped.toggle()
                }
                
                if isFlipped {
                    appModel.speakText(card.back, language: card.language)
                } else {
                    appModel.speakText(card.front, language: "English")
                }
            }
            
            // Audio button
            Button(action: {
                let textToSpeak = isFlipped ? card.back : card.front
                let language = isFlipped ? card.language : "English"
                appModel.speakText(textToSpeak, language: language)
            }) {
                Image(systemName: "speaker.wave.2.fill")
                    .font(.title2)
                    .foregroundColor(.blue)
                    .padding()
                    .background(Circle().fill(Color.blue.opacity(0.1)))
            }
            
            if isFlipped {
                // Rating buttons (only show when flipped)
                ratingButtons
            } else {
                Text("Tap to reveal answer")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .padding()
            }
        }
    }
    
    private func quizContent(card: Flashcard, geometry: GeometryProxy) -> some View {
        VStack(spacing: 30) {
            // Question card
            VStack(spacing: 16) {
                Text("What does this mean?")
                    .font(.headline)
                    .foregroundColor(.secondary)
                
                Text(card.front)
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .multilineTextAlignment(.center)
                    .padding()
                    .frame(maxWidth: .infinity)
                    .background(
                        RoundedRectangle(cornerRadius: 16)
                            .fill(Color.blue.opacity(0.1))
                    )
            }
            
            // Multiple choice options
            if !showingAnswer {
                VStack(spacing: 12) {
                    ForEach(quizOptions, id: \.self) { option in
                        QuizOptionButton(
                            text: option,
                            isSelected: selectedAnswer == option,
                            isCorrect: option == card.back,
                            showResult: showingAnswer
                        ) {
                            selectedAnswer = option
                            showAnswerWithDelay()
                        }
                    }
                }
            } else {
                // Show correct answer
                VStack(spacing: 16) {
                    Text(selectedAnswer == card.back ? "Correct!" : "Incorrect")
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundColor(selectedAnswer == card.back ? .green : .red)
                    
                    Text("Answer: \(card.back)")
                        .font(.headline)
                        .padding()
                        .frame(maxWidth: .infinity)
                        .background(
                            RoundedRectangle(cornerRadius: 16)
                                .fill(Color.green.opacity(0.1))
                        )
                    
                    Button("Continue") {
                        nextCard()
                    }
                    .buttonStyle(.borderedProminent)
                    .controlSize(.large)
                }
            }
        }
    }
    
    private var ratingButtons: some View {
        VStack(spacing: 12) {
            Text("How well did you know this?")
                .font(.subheadline)
                .foregroundColor(.secondary)
            
            HStack(spacing: 12) {
                RatingButton(title: "Again", color: .red, rating: 1) { rating in
                    rateCard(rating)
                }
                
                RatingButton(title: "Hard", color: .orange, rating: 2) { rating in
                    rateCard(rating)
                }
                
                RatingButton(title: "Good", color: .blue, rating: 3) { rating in
                    rateCard(rating)
                }
                
                RatingButton(title: "Easy", color: .green, rating: 4) { rating in
                    rateCard(rating)
                }
            }
        }
    }
    
    private var actionButtons: some View {
        HStack {
            if currentIndex > 0 {
                Button("Previous") {
                    previousCard()
                }
                .buttonStyle(.bordered)
            }
            
            Spacer()
            
            if studyMode == .flashcards && !isFlipped {
                Button("Skip") {
                    rateCard(1) // Skip counts as "Again"
                }
                .buttonStyle(.bordered)
            }
        }
        .padding(.bottom)
    }
    
    // MARK: - Helper Methods
    
    private func setupStudySession() {
        studyCards = appModel.getStudyCards(for: deck, count: appModel.sessionLength)
        sessionStartTime = Date()
        
        if studyMode == .quiz {
            setupQuizMode()
        }
    }
    
    private func setupQuizMode() {
        guard currentIndex < studyCards.count else { return }
        
        let currentCard = studyCards[currentIndex]
        
        // Create quiz options (correct answer + 3 distractors)
        var options = [currentCard.back]
        
        // Get distractors from same category or deck
        let distractors = deck.cards
            .filter { $0.id != currentCard.id && $0.category == currentCard.category }
            .map { $0.back }
            .shuffled()
            .prefix(3)
        
        options.append(contentsOf: Array(distractors))
        
        // If we don't have enough distractors from same category, add from other categories
        if options.count < 4 {
            let moreDistractors = deck.cards
                .filter { $0.id != currentCard.id && !options.contains($0.back) }
                .map { $0.back }
                .shuffled()
                .prefix(4 - options.count)
            
            options.append(contentsOf: Array(moreDistractors))
        }
        
        quizOptions = options.shuffled()
        selectedAnswer = nil
        showingAnswer = false
        timeRemaining = 30
        
        // Start timer
        timer?.invalidate()
        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { _ in
            if timeRemaining > 0 {
                timeRemaining -= 1
            } else {
                // Time's up
                showAnswerWithDelay()
            }
        }
    }
    
    private func showAnswerWithDelay() {
        timer?.invalidate()
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
            withAnimation {
                showingAnswer = true
            }
        }
    }
    
    private func rateCard(_ rating: Int) {
        guard currentIndex < studyCards.count else { return }
        
        let card = studyCards[currentIndex]
        appModel.updateCardProgress(cardId: card.id, rating: rating)
        
        // Record answer
        cardAnswers.append(CardAnswer(
            card: card,
            rating: rating,
            timeSpent: Date().timeIntervalSince(sessionStartTime)
        ))
        
        nextCard()
    }
    
    private func nextCard() {
        if currentIndex + 1 < studyCards.count {
            currentIndex += 1
            isFlipped = false
            
            if studyMode == .quiz {
                setupQuizMode()
            }
        } else {
            // Session complete
            showingResults = true
        }
    }
    
    private func previousCard() {
        if currentIndex > 0 {
            currentIndex -= 1
            isFlipped = false
            
            if studyMode == .quiz {
                setupQuizMode()
            }
        }
    }
}

struct CardFrontView: View {
    let text: String
    let language: String
    
    var body: some View {
        VStack {
            Spacer()
            
            Text(text)
                .font(.largeTitle)
                .fontWeight(.bold)
                .multilineTextAlignment(.center)
                .foregroundColor(.primary)
            
            Spacer()
            
            Text(language)
                .font(.caption)
                .foregroundColor(.secondary)
                .padding(.bottom)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(Color(.systemBackground))
                .shadow(color: .black.opacity(0.1), radius: 8, x: 0, y: 4)
        )
        .padding()
    }
}

struct CardBackView: View {
    let text: String
    let language: String
    
    var body: some View {
        VStack {
            Spacer()
            
            Text(text)
                .font(.largeTitle)
                .fontWeight(.bold)
                .multilineTextAlignment(.center)
                .foregroundColor(.white)
            
            Spacer()
            
            Text(language)
                .font(.caption)
                .foregroundColor(.white.opacity(0.8))
                .padding(.bottom)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(
                    LinearGradient(
                        colors: [.blue, .purple],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .shadow(color: .black.opacity(0.1), radius: 8, x: 0, y: 4)
        )
        .padding()
    }
}

struct RatingButton: View {
    let title: String
    let color: Color
    let rating: Int
    let action: (Int) -> Void
    
    var body: some View {
        Button(action: { action(rating) }) {
            Text(title)
                .font(.subheadline)
                .fontWeight(.semibold)
                .foregroundColor(.white)
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(color)
                .cornerRadius(20)
        }
    }
}

struct QuizOptionButton: View {
    let text: String
    let isSelected: Bool
    let isCorrect: Bool
    let showResult: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack {
                Text(text)
                    .font(.headline)
                    .foregroundColor(textColor)
                    .multilineTextAlignment(.leading)
                
                Spacer()
                
                if showResult && isSelected {
                    Image(systemName: isCorrect ? "checkmark.circle.fill" : "xmark.circle.fill")
                        .foregroundColor(isCorrect ? .green : .red)
                }
            }
            .padding()
            .background(backgroundColor)
            .cornerRadius(12)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(borderColor, lineWidth: 2)
            )
        }
        .disabled(showResult)
    }
    
    private var backgroundColor: Color {
        if showResult {
            if isSelected {
                return isCorrect ? Color.green.opacity(0.1) : Color.red.opacity(0.1)
            } else if isCorrect {
                return Color.green.opacity(0.1)
            }
        } else if isSelected {
            return Color.blue.opacity(0.1)
        }
        return Color(.systemBackground)
    }
    
    private var borderColor: Color {
        if showResult {
            if isSelected {
                return isCorrect ? .green : .red
            } else if isCorrect {
                return .green
            }
        } else if isSelected {
            return .blue
        }
        return Color.gray.opacity(0.3)
    }
    
    private var textColor: Color {
        if showResult {
            if isSelected {
                return isCorrect ? .green : .red
            } else if isCorrect {
                return .green
            }
        } else if isSelected {
            return .blue
        }
        return .primary
    }
}

struct CardAnswer {
    let card: Flashcard
    let rating: Int
    let timeSpent: TimeInterval
}

#Preview {
    FlashcardView(deck: VocabularyData.spanishDeck, studyMode: .flashcards)
        .environmentObject(AppModel())
}
