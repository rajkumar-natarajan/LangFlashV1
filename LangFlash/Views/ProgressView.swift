import SwiftUI
import Charts

struct ProgressView: View {
    @EnvironmentObject var appModel: AppModel
    @State private var selectedTimeframe: TimeFrame = .week
    @State private var selectedDeck: LanguageDeck?
    
    enum TimeFrame: String, CaseIterable {
        case week = "Week"
        case month = "Month"
        case all = "All Time"
    }
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    // Overall stats header
                    overallStatsSection
                    
                    // Time frame picker
                    timeFrameSelector
                    
                    // Progress charts
                    chartsSection
                    
                    // Deck breakdown
                    deckBreakdownSection
                    
                    // Weak cards section
                    weakCardsSection
                    
                    Spacer(minLength: 100)
                }
                .padding()
            }
            .navigationTitle("Progress")
            .background(
                LinearGradient(
                    colors: [Color.purple.opacity(0.1), Color.blue.opacity(0.1)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
        }
    }
    
    private var overallStatsSection: some View {
        VStack(spacing: 20) {
            // Main achievement
            VStack(spacing: 8) {
                Text("\(appModel.getTotalCardsLearned())")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .foregroundColor(.primary)
                
                Text("Total Words Learned")
                    .font(.headline)
                    .foregroundColor(.secondary)
            }
            
            // Stats grid
            LazyVGrid(columns: [
                GridItem(.flexible()),
                GridItem(.flexible())
            ], spacing: 16) {
                OverallStatCard(
                    title: "Current Streak",
                    value: "\(appModel.userStats.currentStreak)",
                    icon: "flame.fill",
                    color: .orange
                )
                
                OverallStatCard(
                    title: "Cards Studied",
                    value: "\(appModel.userStats.totalCardsStudied)",
                    icon: "book.fill",
                    color: .blue
                )
                
                OverallStatCard(
                    title: "Study Time",
                    value: formatTotalTime(appModel.userStats.totalTimeSpent),
                    icon: "clock.fill",
                    color: .green
                )
                
                OverallStatCard(
                    title: "Languages",
                    value: "\(appModel.languageDecks.count)",
                    icon: "globe",
                    color: .purple
                )
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(20)
        .shadow(color: .black.opacity(0.1), radius: 8, x: 0, y: 4)
    }
    
    private var timeFrameSelector: some View {
        Picker("Time Frame", selection: $selectedTimeframe) {
            ForEach(TimeFrame.allCases, id: \.self) { timeframe in
                Text(timeframe.rawValue).tag(timeframe)
            }
        }
        .pickerStyle(SegmentedPickerStyle())
        .padding(.horizontal)
    }
    
    private var chartsSection: some View {
        VStack(spacing: 20) {
            // Progress over time chart
            if #available(iOS 16.0, *) {
                progressChartSection
            } else {
                // Fallback for older iOS versions
                Text("Charts require iOS 16+")
                    .foregroundColor(.secondary)
                    .frame(height: 200)
                    .frame(maxWidth: .infinity)
                    .background(Color(.systemBackground))
                    .cornerRadius(16)
            }
            
            // Accuracy by language chart
            if #available(iOS 16.0, *) {
                accuracyChartSection
            }
        }
    }
    
    @available(iOS 16.0, *)
    private var progressChartSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Learning Progress")
                .font(.headline)
                .fontWeight(.semibold)
            
            Chart {
                ForEach(getProgressData(), id: \.date) { dataPoint in
                    LineMark(
                        x: .value("Date", dataPoint.date),
                        y: .value("Cards Learned", dataPoint.cardsLearned)
                    )
                    .foregroundStyle(.blue)
                    .symbol(Circle().strokeBorder(lineWidth: 2))
                }
            }
            .frame(height: 200)
            .chartXAxis {
                AxisMarks(values: .automatic) { _ in
                    AxisGridLine()
                    AxisTick()
                    AxisValueLabel(format: .dateTime.weekday(.abbreviated))
                }
            }
            .chartYAxis {
                AxisMarks { _ in
                    AxisGridLine()
                    AxisTick()
                    AxisValueLabel()
                }
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.1), radius: 4, x: 0, y: 2)
    }
    
    @available(iOS 16.0, *)
    private var accuracyChartSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Mastery by Language")
                .font(.headline)
                .fontWeight(.semibold)
            
            Chart {
                ForEach(appModel.languageDecks, id: \.id) { deck in
                    BarMark(
                        x: .value("Mastery", appModel.getMasteryPercentage(for: deck) * 100),
                        y: .value("Language", deck.language)
                    )
                    .foregroundStyle(colorForLanguage(deck.language))
                    .cornerRadius(4)
                }
            }
            .frame(height: 200)
            .chartXAxis {
                AxisMarks { _ in
                    AxisGridLine()
                    AxisTick()
                    AxisValueLabel(format: FloatingPointFormatStyle<Double>.Percent())
                }
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.1), radius: 4, x: 0, y: 2)
    }
    
    private var deckBreakdownSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Language Breakdown")
                .font(.headline)
                .fontWeight(.semibold)
            
            VStack(spacing: 12) {
                ForEach(appModel.languageDecks, id: \.id) { deck in
                    DeckProgressRow(deck: deck) {
                        selectedDeck = deck
                    }
                }
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.1), radius: 4, x: 0, y: 2)
    }
    
    private var weakCardsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Cards Needing Review")
                .font(.headline)
                .fontWeight(.semibold)
            
            if weakCards.isEmpty {
                VStack(spacing: 8) {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.largeTitle)
                        .foregroundColor(.green)
                    
                    Text("All caught up!")
                        .font(.headline)
                        .fontWeight(.semibold)
                    
                    Text("No cards need immediate review")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color.green.opacity(0.1))
                .cornerRadius(12)
            } else {
                VStack(spacing: 8) {
                    ForEach(Array(weakCards.prefix(5)), id: \.id) { card in
                        WeakCardRow(card: card)
                    }
                    
                    if weakCards.count > 5 {
                        Text("+ \(weakCards.count - 5) more cards")
                            .font(.caption)
                            .foregroundColor(.secondary)
                            .padding(.top, 4)
                    }
                }
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.1), radius: 4, x: 0, y: 2)
    }
    
    // MARK: - Computed Properties
    
    private var weakCards: [Flashcard] {
        var weak: [Flashcard] = []
        
        for deck in appModel.languageDecks {
            for card in deck.cards {
                if let progress = appModel.cardProgress[card.id],
                   progress.reviewCount > 0,
                   Double(progress.correctCount) / Double(progress.reviewCount) < 0.6 {
                    weak.append(card)
                }
            }
        }
        
        return weak.sorted { card1, card2 in
            let progress1 = appModel.cardProgress[card1.id]!
            let progress2 = appModel.cardProgress[card2.id]!
            return Double(progress1.correctCount) / Double(progress1.reviewCount) <
                   Double(progress2.correctCount) / Double(progress2.reviewCount)
        }
    }
    
    // MARK: - Helper Methods
    
    private func formatTotalTime(_ time: TimeInterval) -> String {
        let hours = Int(time) / 3600
        let minutes = (Int(time) % 3600) / 60
        
        if hours > 0 {
            return "\(hours)h \(minutes)m"
        } else {
            return "\(minutes)m"
        }
    }
    
    private func getProgressData() -> [ProgressDataPoint] {
        // Mock data for demonstration - in a real app, you'd track this over time
        let calendar = Calendar.current
        let now = Date()
        
        return (0..<7).compactMap { daysBack in
            guard let date = calendar.date(byAdding: .day, value: -daysBack, to: now) else { return nil }
            
            // Simulate learning progress
            let cardsLearned = max(0, appModel.getTotalCardsLearned() - (daysBack * 2))
            
            return ProgressDataPoint(date: date, cardsLearned: cardsLearned)
        }.reversed()
    }
    
    private func colorForLanguage(_ language: String) -> Color {
        switch language {
        case "Spanish": return .red
        case "French": return .blue
        case "German": return .orange
        case "Italian": return .green
        case "Chinese": return .red
        default: return .blue
        }
    }
}

struct OverallStatCard: View {
    let title: String
    let value: String
    let icon: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(color)
            
            Text(value)
                .font(.title2)
                .fontWeight(.bold)
                .foregroundColor(.primary)
            
            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(height: 100)
        .frame(maxWidth: .infinity)
        .background(color.opacity(0.1))
        .cornerRadius(12)
    }
}

struct DeckProgressRow: View {
    let deck: LanguageDeck
    let action: () -> Void
    @EnvironmentObject var appModel: AppModel
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 16) {
                Text(deck.flagEmoji)
                    .font(.title2)
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(deck.language)
                        .font(.headline)
                        .fontWeight(.semibold)
                        .foregroundColor(.primary)
                    
                    Text("\(learnedCards) of \(deck.cards.count) learned")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                // Progress circle
                ZStack {
                    Circle()
                        .stroke(Color.gray.opacity(0.3), lineWidth: 4)
                        .frame(width: 40, height: 40)
                    
                    Circle()
                        .trim(from: 0, to: masteryPercentage)
                        .stroke(colorForLanguage(deck.language), lineWidth: 4)
                        .frame(width: 40, height: 40)
                        .rotationEffect(.degrees(-90))
                    
                    Text("\(Int(masteryPercentage * 100))%")
                        .font(.caption2)
                        .fontWeight(.bold)
                }
                
                Image(systemName: "chevron.right")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            .padding(.vertical, 8)
        }
        .buttonStyle(PlainButtonStyle())
    }
    
    private var masteryPercentage: Double {
        return appModel.getMasteryPercentage(for: deck)
    }
    
    private var learnedCards: Int {
        return deck.cards.compactMap { appModel.cardProgress[$0.id] }.filter { $0.isLearned }.count
    }
    
    private func colorForLanguage(_ language: String) -> Color {
        switch language {
        case "Spanish": return .red
        case "French": return .blue
        case "German": return .orange
        case "Italian": return .green
        case "Chinese": return .red
        default: return .blue
        }
    }
}

struct WeakCardRow: View {
    let card: Flashcard
    @EnvironmentObject var appModel: AppModel
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(card.front)
                    .font(.subheadline)
                    .fontWeight(.medium)
                
                Text(card.back)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            VStack(alignment: .trailing, spacing: 4) {
                Text(accuracyText)
                    .font(.caption)
                    .fontWeight(.semibold)
                    .foregroundColor(.red)
                
                Text(card.language)
                    .font(.caption2)
                    .foregroundColor(.secondary)
            }
        }
        .padding(.vertical, 4)
    }
    
    private var accuracyText: String {
        guard let progress = appModel.cardProgress[card.id],
              progress.reviewCount > 0 else { return "New" }
        
        let accuracy = Double(progress.correctCount) / Double(progress.reviewCount) * 100
        return "\(Int(accuracy))% accuracy"
    }
}

struct ProgressDataPoint {
    let date: Date
    let cardsLearned: Int
}

#Preview {
    ProgressView()
        .environmentObject(AppModel())
}
