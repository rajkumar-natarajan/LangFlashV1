import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var appModel: AppModel
    @State private var showingResetAlert = false
    @State private var showingAbout = false
    
    var body: some View {
        NavigationView {
            List {
                // Study Settings Section
                Section("Study Settings") {
                    // Session length
                    HStack {
                        Image(systemName: "clock.fill")
                            .foregroundColor(.blue)
                            .frame(width: 24)
                        
                        Text("Session Length")
                        
                        Spacer()
                        
                        Picker("Session Length", selection: $appModel.sessionLength) {
                            ForEach([5, 10, 15, 20, 25], id: \.self) { length in
                                Text("\(length) cards").tag(length)
                            }
                        }
                        .pickerStyle(MenuPickerStyle())
                        .onChange(of: appModel.sessionLength) { newValue in
                            appModel.updateSessionLength(newValue)
                        }
                    }
                    
                    // Daily goal
                    HStack {
                        Image(systemName: "target")
                            .foregroundColor(.green)
                            .frame(width: 24)
                        
                        Text("Daily Goal")
                        
                        Spacer()
                        
                        Picker("Daily Goal", selection: $appModel.dailyGoal) {
                            ForEach([5, 10, 15, 20, 25, 30, 50], id: \.self) { goal in
                                Text("\(goal) cards").tag(goal)
                            }
                        }
                        .pickerStyle(MenuPickerStyle())
                        .onChange(of: appModel.dailyGoal) { newValue in
                            appModel.updateDailyGoal(newValue)
                        }
                    }
                }
                
                // Audio Settings Section
                Section("Audio Settings") {
                    // Audio enabled toggle
                    HStack {
                        Image(systemName: appModel.audioEnabled ? "speaker.wave.2.fill" : "speaker.slash.fill")
                            .foregroundColor(appModel.audioEnabled ? .blue : .gray)
                            .frame(width: 24)
                        
                        Text("Audio Pronunciation")
                        
                        Spacer()
                        
                        Toggle("", isOn: $appModel.audioEnabled)
                            .onChange(of: appModel.audioEnabled) { newValue in
                                appModel.updateAudioEnabled(newValue)
                            }
                    }
                    
                    if appModel.audioEnabled {
                        // Speech rate
                        VStack(alignment: .leading, spacing: 8) {
                            HStack {
                                Image(systemName: "speedometer")
                                    .foregroundColor(.orange)
                                    .frame(width: 24)
                                
                                Text("Speech Rate")
                            }
                            
                            HStack {
                                Text("Slow")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                                
                                Slider(value: $appModel.speechRate, in: 0.1...1.0, step: 0.1)
                                    .onChange(of: appModel.speechRate) { newValue in
                                        appModel.updateSpeechRate(newValue)
                                    }
                                
                                Text("Fast")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                        }
                        .padding(.vertical, 4)
                    }
                }
                
                // Statistics Section
                Section("Statistics") {
                    NavigationLink(destination: DetailedStatsView()) {
                        HStack {
                            Image(systemName: "chart.bar.fill")
                                .foregroundColor(.purple)
                                .frame(width: 24)
                            
                            Text("Detailed Statistics")
                        }
                    }
                    
                    HStack {
                        Image(systemName: "flame.fill")
                            .foregroundColor(.orange)
                            .frame(width: 24)
                        
                        Text("Current Streak")
                        
                        Spacer()
                        
                        Text("\(appModel.userStats.currentStreak) days")
                            .foregroundColor(.secondary)
                    }
                    
                    HStack {
                        Image(systemName: "book.fill")
                            .foregroundColor(.blue)
                            .frame(width: 24)
                        
                        Text("Total Cards Studied")
                        
                        Spacer()
                        
                        Text("\(appModel.userStats.totalCardsStudied)")
                            .foregroundColor(.secondary)
                    }
                    
                    HStack {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundColor(.green)
                            .frame(width: 24)
                        
                        Text("Words Learned")
                        
                        Spacer()
                        
                        Text("\(appModel.getTotalCardsLearned())")
                            .foregroundColor(.secondary)
                    }
                }
                
                // Data Management Section
                Section("Data Management") {
                    Button(action: {
                        showingResetAlert = true
                    }) {
                        HStack {
                            Image(systemName: "arrow.clockwise.circle.fill")
                                .foregroundColor(.red)
                                .frame(width: 24)
                            
                            Text("Reset All Progress")
                                .foregroundColor(.red)
                        }
                    }
                    
                    Button(action: exportProgress) {
                        HStack {
                            Image(systemName: "square.and.arrow.up.fill")
                                .foregroundColor(.blue)
                                .frame(width: 24)
                            
                            Text("Export Progress")
                        }
                    }
                }
                
                // About Section
                Section("About") {
                    Button(action: {
                        showingAbout = true
                    }) {
                        HStack {
                            Image(systemName: "info.circle.fill")
                                .foregroundColor(.blue)
                                .frame(width: 24)
                            
                            Text("About LangFlash")
                        }
                    }
                    
                    HStack {
                        Image(systemName: "doc.text.fill")
                            .foregroundColor(.gray)
                            .frame(width: 24)
                        
                        Text("Version")
                        
                        Spacer()
                        
                        Text("1.0.0")
                            .foregroundColor(.secondary)
                    }
                    
                    Link(destination: URL(string: "https://example.com/privacy")!) {
                        HStack {
                            Image(systemName: "hand.raised.fill")
                                .foregroundColor(.green)
                                .frame(width: 24)
                            
                            Text("Privacy Policy")
                        }
                    }
                    
                    Link(destination: URL(string: "https://example.com/support")!) {
                        HStack {
                            Image(systemName: "questionmark.circle.fill")
                                .foregroundColor(.orange)
                                .frame(width: 24)
                            
                            Text("Support")
                        }
                    }
                }
            }
            .navigationTitle("Settings")
        }
        .alert("Reset Progress", isPresented: $showingResetAlert) {
            Button("Cancel", role: .cancel) { }
            Button("Reset", role: .destructive) {
                appModel.resetAllProgress()
            }
        } message: {
            Text("This will permanently delete all your learning progress. This action cannot be undone.")
        }
        .sheet(isPresented: $showingAbout) {
            AboutView()
        }
    }
    
    private func exportProgress() {
        // TODO: Implement progress export functionality
        // This would create a shareable file with user's progress data
    }
}

struct DetailedStatsView: View {
    @EnvironmentObject var appModel: AppModel
    
    var body: some View {
        List {
            Section("Learning Progress") {
                ForEach(appModel.languageDecks, id: \.id) { deck in
                    LanguageStatsRow(deck: deck)
                }
            }
            
            Section("Study Habits") {
                HStack {
                    Text("Average Session Length")
                    Spacer()
                    Text("\(averageSessionLength) cards")
                        .foregroundColor(.secondary)
                }
                
                HStack {
                    Text("Study Days This Month")
                    Spacer()
                    Text("\(studyDaysThisMonth) days")
                        .foregroundColor(.secondary)
                }
                
                HStack {
                    Text("Longest Streak")
                    Spacer()
                    Text("\(longestStreak) days")
                        .foregroundColor(.secondary)
                }
            }
            
            Section("Performance") {
                HStack {
                    Text("Overall Accuracy")
                    Spacer()
                    Text("\(Int(overallAccuracy * 100))%")
                        .foregroundColor(.secondary)
                }
                
                HStack {
                    Text("Hardest Category")
                    Spacer()
                    Text(hardestCategory)
                        .foregroundColor(.secondary)
                }
                
                HStack {
                    Text("Easiest Category")
                    Spacer()
                    Text(easiestCategory)
                        .foregroundColor(.secondary)
                }
            }
        }
        .navigationTitle("Detailed Statistics")
        .navigationBarTitleDisplayMode(.inline)
    }
    
    // MARK: - Computed Properties
    
    private var averageSessionLength: Int {
        // Mock calculation - in real app, track session lengths
        return appModel.sessionLength
    }
    
    private var studyDaysThisMonth: Int {
        // Mock calculation - in real app, track study dates
        return min(appModel.userStats.currentStreak, 30)
    }
    
    private var longestStreak: Int {
        // Mock calculation - in real app, track historical streaks
        return appModel.userStats.currentStreak
    }
    
    private var overallAccuracy: Double {
        let allProgress = appModel.cardProgress.values
        let totalReviews = allProgress.reduce(0) { $0 + $1.reviewCount }
        let totalCorrect = allProgress.reduce(0) { $0 + $1.correctCount }
        
        guard totalReviews > 0 else { return 0 }
        return Double(totalCorrect) / Double(totalReviews)
    }
    
    private var hardestCategory: String {
        // Calculate which category has lowest accuracy
        var categoryStats: [String: (correct: Int, total: Int)] = [:]
        
        for deck in appModel.languageDecks {
            for card in deck.cards {
                if let progress = appModel.cardProgress[card.id], progress.reviewCount > 0 {
                    let current = categoryStats[card.category] ?? (correct: 0, total: 0)
                    categoryStats[card.category] = (
                        correct: current.correct + progress.correctCount,
                        total: current.total + progress.reviewCount
                    )
                }
            }
        }
        
        let worstCategory = categoryStats.min { first, second in
            let firstAccuracy = Double(first.value.correct) / Double(first.value.total)
            let secondAccuracy = Double(second.value.correct) / Double(second.value.total)
            return firstAccuracy < secondAccuracy
        }
        
        return worstCategory?.key ?? "N/A"
    }
    
    private var easiestCategory: String {
        // Calculate which category has highest accuracy
        var categoryStats: [String: (correct: Int, total: Int)] = [:]
        
        for deck in appModel.languageDecks {
            for card in deck.cards {
                if let progress = appModel.cardProgress[card.id], progress.reviewCount > 0 {
                    let current = categoryStats[card.category] ?? (correct: 0, total: 0)
                    categoryStats[card.category] = (
                        correct: current.correct + progress.correctCount,
                        total: current.total + progress.reviewCount
                    )
                }
            }
        }
        
        let bestCategory = categoryStats.max { first, second in
            let firstAccuracy = Double(first.value.correct) / Double(first.value.total)
            let secondAccuracy = Double(second.value.correct) / Double(second.value.total)
            return firstAccuracy < secondAccuracy
        }
        
        return bestCategory?.key ?? "N/A"
    }
}

struct LanguageStatsRow: View {
    let deck: LanguageDeck
    @EnvironmentObject var appModel: AppModel
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(deck.flagEmoji)
                Text(deck.language)
                    .font(.headline)
                    .fontWeight(.semibold)
                
                Spacer()
                
                Text("\(Int(masteryPercentage * 100))%")
                    .font(.headline)
                    .fontWeight(.bold)
                    .foregroundColor(colorForLanguage(deck.language))
            }
            
            VStack(alignment: .leading, spacing: 4) {
                ProgressDetailRow(
                    title: "Learned",
                    value: "\(learnedCards)/\(deck.cards.count)",
                    color: .green
                )
                
                ProgressDetailRow(
                    title: "Due for Review",
                    value: "\(dueCards)",
                    color: .orange
                )
                
                ProgressDetailRow(
                    title: "Accuracy",
                    value: "\(Int(accuracy * 100))%",
                    color: .blue
                )
            }
        }
        .padding(.vertical, 4)
    }
    
    private var masteryPercentage: Double {
        return appModel.getMasteryPercentage(for: deck)
    }
    
    private var learnedCards: Int {
        return deck.cards.compactMap { appModel.cardProgress[$0.id] }.filter { $0.isLearned }.count
    }
    
    private var dueCards: Int {
        return appModel.getDueCards(for: deck).count
    }
    
    private var accuracy: Double {
        let deckProgress = deck.cards.compactMap { appModel.cardProgress[$0.id] }
        let totalReviews = deckProgress.reduce(0) { $0 + $1.reviewCount }
        let totalCorrect = deckProgress.reduce(0) { $0 + $1.correctCount }
        
        guard totalReviews > 0 else { return 0 }
        return Double(totalCorrect) / Double(totalReviews)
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

struct ProgressDetailRow: View {
    let title: String
    let value: String
    let color: Color
    
    var body: some View {
        HStack {
            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
            
            Spacer()
            
            Text(value)
                .font(.caption)
                .fontWeight(.semibold)
                .foregroundColor(color)
        }
    }
}

struct AboutView: View {
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    // App icon and title
                    VStack(spacing: 16) {
                        Image(systemName: "book.fill")
                            .font(.system(size: 80))
                            .foregroundColor(.blue)
                        
                        Text("LangFlash")
                            .font(.largeTitle)
                            .fontWeight(.bold)
                        
                        Text("Master Words Offline – Anytime, Anywhere")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                    }
                    
                    // Description
                    VStack(alignment: .leading, spacing: 16) {
                        Text("About LangFlash")
                            .font(.headline)
                            .fontWeight(.semibold)
                        
                        Text("LangFlash is your offline companion for learning vocabulary in 5 languages: Spanish, French, German, Italian, and Chinese. With 500 carefully curated words and a smart spaced repetition system, you'll master new vocabulary efficiently and effectively.")
                            .font(.body)
                            .foregroundColor(.secondary)
                        
                        Text("Features:")
                            .font(.subheadline)
                            .fontWeight(.semibold)
                            .padding(.top)
                        
                        VStack(alignment: .leading, spacing: 8) {
                            FeatureRow(text: "500 essential vocabulary words across 5 languages")
                            FeatureRow(text: "Smart spaced repetition for optimal learning")
                            FeatureRow(text: "Audio pronunciation with native voices")
                            FeatureRow(text: "Multiple study modes: flashcards and quizzes")
                            FeatureRow(text: "Detailed progress tracking and statistics")
                            FeatureRow(text: "100% offline - no internet required")
                            FeatureRow(text: "Complete privacy - all data stays on your device")
                        }
                    }
                    
                    // Version info
                    VStack(spacing: 8) {
                        Text("Version 1.0.0")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        
                        Text("Built with SwiftUI for iOS 17+")
                            .font(.caption2)
                            .foregroundColor(.secondary)
                    }
                    
                    Spacer(minLength: 50)
                }
                .padding()
            }
            .navigationTitle("About")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }
}

struct FeatureRow: View {
    let text: String
    
    var body: some View {
        HStack(alignment: .top, spacing: 8) {
            Image(systemName: "checkmark.circle.fill")
                .foregroundColor(.green)
                .font(.caption)
                .padding(.top, 2)
            
            Text(text)
                .font(.caption)
                .foregroundColor(.secondary)
        }
    }
}

#Preview {
    SettingsView()
        .environmentObject(AppModel())
}
