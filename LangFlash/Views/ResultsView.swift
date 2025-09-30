import SwiftUI

struct ResultsView: View {
    let deck: LanguageDeck
    let answers: [CardAnswer]
    let studyMode: StudyMode
    let sessionTime: TimeInterval
    let onDismiss: () -> Void
    
    @EnvironmentObject var appModel: AppModel
    @State private var showingConfetti = false
    
    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                // Header
                headerSection
                
                // Summary stats
                summarySection
                
                // Performance breakdown
                performanceSection
                
                // Action buttons
                actionButtons
                
                Spacer(minLength: 50)
            }
            .padding()
        }
        .background(
            LinearGradient(
                colors: [Color.green.opacity(0.1), Color.blue.opacity(0.1)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .onAppear {
            checkForCelebration()
        }
    }
    
    private var headerSection: some View {
        VStack(spacing: 16) {
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 60))
                .foregroundColor(.green)
            
            Text("Session Complete!")
                .font(.largeTitle)
                .fontWeight(.bold)
            
            Text(deck.flagEmoji + " " + deck.language)
                .font(.title2)
                .foregroundColor(.secondary)
        }
    }
    
    private var summarySection: some View {
        VStack(spacing: 20) {
            // Main score circle
            ZStack {
                Circle()
                    .stroke(Color.gray.opacity(0.3), lineWidth: 12)
                    .frame(width: 120, height: 120)
                
                Circle()
                    .trim(from: 0, to: scorePercentage / 100)
                    .stroke(
                        AngularGradient(
                            colors: [.green, .blue],
                            center: .center
                        ),
                        style: StrokeStyle(lineWidth: 12, lineCap: .round)
                    )
                    .frame(width: 120, height: 120)
                    .rotationEffect(.degrees(-90))
                
                VStack {
                    Text("\(Int(scorePercentage))%")
                        .font(.title)
                        .fontWeight(.bold)
                    
                    Text("Score")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            
            // Quick stats grid
            LazyVGrid(columns: [
                GridItem(.flexible()),
                GridItem(.flexible()),
                GridItem(.flexible())
            ], spacing: 16) {
                StatBubble(
                    title: "Correct",
                    value: "\(correctAnswers)",
                    color: .green
                )
                
                StatBubble(
                    title: "Total",
                    value: "\(answers.count)",
                    color: .blue
                )
                
                StatBubble(
                    title: "Time",
                    value: formatTime(sessionTime),
                    color: .orange
                )
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(20)
        .shadow(color: .black.opacity(0.1), radius: 8, x: 0, y: 4)
    }
    
    private var performanceSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Performance Breakdown")
                .font(.headline)
                .fontWeight(.semibold)
            
            VStack(spacing: 12) {
                PerformanceRow(
                    title: "Easy Cards",
                    count: easyCards,
                    total: answers.count,
                    color: .green
                )
                
                PerformanceRow(
                    title: "Good Cards",
                    count: goodCards,
                    total: answers.count,
                    color: .blue
                )
                
                PerformanceRow(
                    title: "Hard Cards",
                    count: hardCards,
                    total: answers.count,
                    color: .orange
                )
                
                PerformanceRow(
                    title: "Again Cards",
                    count: againCards,
                    total: answers.count,
                    color: .red
                )
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(20)
        .shadow(color: .black.opacity(0.1), radius: 8, x: 0, y: 4)
    }
    
    private var actionButtons: some View {
        VStack(spacing: 16) {
            // Study again button
            Button(action: {
                // TODO: Restart session with same cards
                onDismiss()
            }) {
                HStack {
                    Image(systemName: "arrow.clockwise")
                    Text("Study Again")
                }
                .font(.headline)
                .fontWeight(.semibold)
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding()
                .background(
                    LinearGradient(
                        colors: [.blue, .purple],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .cornerRadius(16)
            }
            
            // Return to home
            Button(action: onDismiss) {
                HStack {
                    Image(systemName: "house.fill")
                    Text("Return to Home")
                }
                .font(.headline)
                .fontWeight(.semibold)
                .foregroundColor(.blue)
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color.blue.opacity(0.1))
                .cornerRadius(16)
            }
        }
    }
    
    // MARK: - Computed Properties
    
    private var scorePercentage: Double {
        guard !answers.isEmpty else { return 0 }
        return Double(correctAnswers) / Double(answers.count) * 100
    }
    
    private var correctAnswers: Int {
        return answers.filter { $0.rating >= 3 }.count
    }
    
    private var easyCards: Int {
        return answers.filter { $0.rating == 4 }.count
    }
    
    private var goodCards: Int {
        return answers.filter { $0.rating == 3 }.count
    }
    
    private var hardCards: Int {
        return answers.filter { $0.rating == 2 }.count
    }
    
    private var againCards: Int {
        return answers.filter { $0.rating == 1 }.count
    }
    
    // MARK: - Helper Methods
    
    private func checkForCelebration() {
        if scorePercentage >= 80 {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                // Show celebration animation (could add haptic feedback here)
                showingConfetti = true
            }
        }
    }
    
    private func formatTime(_ time: TimeInterval) -> String {
        let minutes = Int(time) / 60
        let seconds = Int(time) % 60
        return String(format: "%d:%02d", minutes, seconds)
    }
}

struct StatBubble: View {
    let title: String
    let value: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 8) {
            Text(value)
                .font(.title2)
                .fontWeight(.bold)
                .foregroundColor(color)
            
            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .frame(height: 60)
        .frame(maxWidth: .infinity)
        .background(color.opacity(0.1))
        .cornerRadius(12)
    }
}

struct PerformanceRow: View {
    let title: String
    let count: Int
    let total: Int
    let color: Color
    
    var body: some View {
        HStack {
            Circle()
                .fill(color)
                .frame(width: 12, height: 12)
            
            Text(title)
                .font(.subheadline)
                .fontWeight(.medium)
            
            Spacer()
            
            Text("\(count)")
                .font(.subheadline)
                .fontWeight(.semibold)
                .foregroundColor(color)
            
            // Progress bar
            GeometryReader { geometry in
                HStack {
                    Rectangle()
                        .fill(color)
                        .frame(width: geometry.size.width * (Double(count) / Double(total)))
                        .frame(height: 4)
                    
                    Spacer()
                }
            }
            .frame(width: 50, height: 4)
            .background(color.opacity(0.2))
            .cornerRadius(2)
        }
    }
}

#Preview {
    ResultsView(
        deck: VocabularyData.spanishDeck,
        answers: [
            CardAnswer(card: VocabularyData.spanishDeck.cards[0], rating: 4, timeSpent: 5.0),
            CardAnswer(card: VocabularyData.spanishDeck.cards[1], rating: 3, timeSpent: 8.0),
            CardAnswer(card: VocabularyData.spanishDeck.cards[2], rating: 2, timeSpent: 12.0)
        ],
        studyMode: .flashcards,
        sessionTime: 120.0
    ) {}
    .environmentObject(AppModel())
}
