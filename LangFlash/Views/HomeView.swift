import SwiftUI

struct HomeView: View {
    @EnvironmentObject var appModel: AppModel
    @State private var showingDeckSelection = false
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    // Header with greeting and stats
                    headerSection
                    
                    // Daily progress
                    dailyProgressSection
                    
                    // Language decks carousel
                    languageDecksSection
                    
                    // Quick start button
                    quickStartSection
                    
                    Spacer(minLength: 100)
                }
                .padding()
            }
            .navigationTitle("LangFlash")
            .background(
                LinearGradient(
                    colors: [Color.blue.opacity(0.1), Color.purple.opacity(0.1)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
        }
        .sheet(isPresented: $showingDeckSelection) {
            DeckSelectionView()
        }
    }
    
    private var headerSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                VStack(alignment: .leading) {
                    Text("Welcome back!")
                        .font(.title2)
                        .fontWeight(.semibold)
                    
                    Text("Ready to learn some new words?")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                // Streak indicator
                VStack {
                    Image(systemName: "flame.fill")
                        .foregroundColor(.orange)
                        .font(.title2)
                    
                    Text("\(appModel.userStats.currentStreak)")
                        .font(.headline)
                        .fontWeight(.bold)
                    
                    Text("day streak")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                .padding(.horizontal)
                .padding(.vertical, 8)
                .background(Color.orange.opacity(0.1))
                .cornerRadius(12)
            }
        }
    }
    
    private var dailyProgressSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Today's Progress")
                    .font(.headline)
                    .fontWeight(.semibold)
                
                Spacer()
                
                Text("\(todayCardsStudied)/\(appModel.dailyGoal)")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
            
            SwiftUI.ProgressView(value: Double(todayCardsStudied), total: Double(appModel.dailyGoal))
                .progressViewStyle(LinearProgressViewStyle(tint: .blue))
                .scaleEffect(x: 1, y: 2, anchor: .center)
            
            if todayCardsStudied >= appModel.dailyGoal {
                HStack {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundColor(.green)
                    Text("Daily goal achieved! 🎉")
                        .font(.subheadline)
                        .fontWeight(.medium)
                }
                .foregroundColor(.green)
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.1), radius: 4, x: 0, y: 2)
    }
    
    private var languageDecksSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Language Decks")
                .font(.headline)
                .fontWeight(.semibold)
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 16) {
                    ForEach(appModel.languageDecks) { deck in
                        DeckCardView(deck: deck) {
                            appModel.selectedDeck = deck
                            showingDeckSelection = true
                        }
                    }
                }
                .padding(.horizontal)
            }
        }
    }
    
    private var quickStartSection: some View {
        VStack(spacing: 16) {
            Text("Quick Start")
                .font(.headline)
                .fontWeight(.semibold)
            
            Button(action: {
                startReviewSession()
            }) {
                HStack {
                    Image(systemName: "play.circle.fill")
                        .font(.title2)
                    
                    VStack(alignment: .leading) {
                        Text("Review Due Cards")
                            .font(.headline)
                            .fontWeight(.semibold)
                        
                        Text("\(totalDueCards) cards ready")
                            .font(.subheadline)
                            .opacity(0.8)
                    }
                    
                    Spacer()
                    
                    Image(systemName: "chevron.right")
                        .font(.title3)
                }
                .foregroundColor(.white)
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
            .disabled(totalDueCards == 0)
            .opacity(totalDueCards == 0 ? 0.6 : 1.0)
        }
    }
    
    // MARK: - Computed Properties
    
    private var todayCardsStudied: Int {
        guard let lastStudy = appModel.userStats.lastStudyDate else { return 0 }
        let today = Calendar.current.startOfDay(for: Date())
        let studyDay = Calendar.current.startOfDay(for: lastStudy)
        
        if Calendar.current.isDate(today, inSameDayAs: studyDay) {
            return min(appModel.userStats.totalCardsStudied, appModel.dailyGoal)
        }
        return 0
    }
    
    private var totalDueCards: Int {
        return appModel.languageDecks.reduce(0) { total, deck in
            total + appModel.getDueCards(for: deck).count
        }
    }
    
    // MARK: - Methods
    
    private func startReviewSession() {
        // Find deck with most due cards
        if let bestDeck = appModel.languageDecks.max(by: { deck1, deck2 in
            appModel.getDueCards(for: deck1).count < appModel.getDueCards(for: deck2).count
        }) {
            appModel.selectedDeck = bestDeck
            showingDeckSelection = true
        }
    }
}

struct DeckCardView: View {
    let deck: LanguageDeck
    let action: () -> Void
    @EnvironmentObject var appModel: AppModel
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 12) {
                // Flag and language name
                VStack(spacing: 8) {
                    Text(deck.flagEmoji)
                        .font(.system(size: 40))
                    
                    Text(deck.language)
                        .font(.headline)
                        .fontWeight(.semibold)
                        .foregroundColor(.primary)
                }
                
                // Progress ring
                ZStack {
                    Circle()
                        .stroke(Color.gray.opacity(0.3), lineWidth: 6)
                        .frame(width: 60, height: 60)
                    
                    Circle()
                        .trim(from: 0, to: masteryPercentage)
                        .stroke(
                            AngularGradient(
                                colors: [.green, .blue],
                                center: .center
                            ),
                            style: StrokeStyle(lineWidth: 6, lineCap: .round)
                        )
                        .frame(width: 60, height: 60)
                        .rotationEffect(.degrees(-90))
                    
                    Text("\(Int(masteryPercentage * 100))%")
                        .font(.caption)
                        .fontWeight(.bold)
                }
                
                // Stats
                VStack(spacing: 4) {
                    Text("\(dueCards) due")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    
                    Text("\(learnedCards)/\(deck.cards.count) learned")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            .padding()
            .frame(width: 140, height: 180)
            .background(Color(.systemBackground))
            .cornerRadius(16)
            .shadow(color: .black.opacity(0.1), radius: 4, x: 0, y: 2)
        }
        .buttonStyle(PlainButtonStyle())
    }
    
    private var masteryPercentage: Double {
        return appModel.getMasteryPercentage(for: deck)
    }
    
    private var dueCards: Int {
        return appModel.getDueCards(for: deck).count
    }
    
    private var learnedCards: Int {
        return deck.cards.compactMap { appModel.cardProgress[$0.id] }.filter { $0.isLearned }.count
    }
}

#Preview {
    HomeView()
        .environmentObject(AppModel())
}
