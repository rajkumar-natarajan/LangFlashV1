import SwiftUI

struct DeckSelectionView: View {
    @EnvironmentObject var appModel: AppModel
    @Environment(\.dismiss) private var dismiss
    @State private var showingFlashcards = false
    @State private var showingQuiz = false
    
    var body: some View {
        NavigationView {
            VStack(spacing: 20) {
                if let deck = appModel.selectedDeck {
                    // Deck header
                    deckHeader(deck)
                    
                    // Study options
                    studyOptionsSection(deck)
                    
                    // Deck statistics
                    statisticsSection(deck)
                    
                    Spacer()
                } else {
                    Text("No deck selected")
                        .foregroundColor(.secondary)
                }
            }
            .padding()
            .navigationTitle("Study Mode")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
        .fullScreenCover(isPresented: $showingFlashcards) {
            if let deck = appModel.selectedDeck {
                FlashcardView(deck: deck, studyMode: .flashcards)
            }
        }
        .fullScreenCover(isPresented: $showingQuiz) {
            if let deck = appModel.selectedDeck {
                FlashcardView(deck: deck, studyMode: .quiz)
            }
        }
    }
    
    private func deckHeader(_ deck: LanguageDeck) -> some View {
        VStack(spacing: 16) {
            Text(deck.flagEmoji)
                .font(.system(size: 80))
            
            Text(deck.language)
                .font(.largeTitle)
                .fontWeight(.bold)
            
            Text("\(deck.cards.count) vocabulary words")
                .font(.subheadline)
                .foregroundColor(.secondary)
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(
                    LinearGradient(
                        colors: [colorForLanguage(deck.language).opacity(0.2), colorForLanguage(deck.language).opacity(0.1)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
        )
    }
    
    private func studyOptionsSection(_ deck: LanguageDeck) -> some View {
        VStack(spacing: 16) {
            Text("Study Options")
                .font(.headline)
                .fontWeight(.semibold)
                .frame(maxWidth: .infinity, alignment: .leading)
            
            VStack(spacing: 12) {
                StudyOptionCard(
                    icon: "rectangle.stack.fill",
                    title: "Flashcards",
                    subtitle: "Review with flip cards",
                    color: .blue,
                    dueCount: appModel.getDueCards(for: deck).count
                ) {
                    showingFlashcards = true
                }
                
                StudyOptionCard(
                    icon: "questionmark.circle.fill",
                    title: "Quiz Mode",
                    subtitle: "Multiple choice practice",
                    color: .green,
                    dueCount: appModel.getDueCards(for: deck).count
                ) {
                    showingQuiz = true
                }
            }
        }
    }
    
    private func statisticsSection(_ deck: LanguageDeck) -> some View {
        VStack(spacing: 16) {
            Text("Your Progress")
                .font(.headline)
                .fontWeight(.semibold)
                .frame(maxWidth: .infinity, alignment: .leading)
            
            LazyVGrid(columns: [
                GridItem(.flexible()),
                GridItem(.flexible())
            ], spacing: 16) {
                StatCard(
                    title: "Mastery",
                    value: "\(Int(appModel.getMasteryPercentage(for: deck) * 100))%",
                    icon: "target",
                    color: .orange
                )
                
                StatCard(
                    title: "Due Cards",
                    value: "\(appModel.getDueCards(for: deck).count)",
                    icon: "clock.fill",
                    color: .red
                )
                
                StatCard(
                    title: "Learned",
                    value: "\(learnedCards(deck))",
                    icon: "checkmark.circle.fill",
                    color: .green
                )
                
                StatCard(
                    title: "Total Words",
                    value: "\(deck.cards.count)",
                    icon: "book.fill",
                    color: .blue
                )
            }
        }
    }
    
    private func learnedCards(_ deck: LanguageDeck) -> Int {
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

struct StudyOptionCard: View {
    let icon: String
    let title: String
    let subtitle: String
    let color: Color
    let dueCount: Int
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 16) {
                Image(systemName: icon)
                    .font(.title2)
                    .foregroundColor(color)
                    .frame(width: 40, height: 40)
                    .background(color.opacity(0.1))
                    .cornerRadius(10)
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(.headline)
                        .fontWeight(.semibold)
                        .foregroundColor(.primary)
                    
                    Text(subtitle)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                if dueCount > 0 {
                    VStack {
                        Text("\(dueCount)")
                            .font(.caption)
                            .fontWeight(.bold)
                            .foregroundColor(.white)
                        
                        Text("due")
                            .font(.caption2)
                            .foregroundColor(.white)
                    }
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(color)
                    .cornerRadius(8)
                }
                
                Image(systemName: "chevron.right")
                    .foregroundColor(.secondary)
            }
            .padding()
            .background(Color(.systemBackground))
            .cornerRadius(16)
            .shadow(color: .black.opacity(0.1), radius: 4, x: 0, y: 2)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

struct StatCard: View {
    let title: String
    let value: String
    let icon: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 8) {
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
        }
        .frame(height: 80)
        .frame(maxWidth: .infinity)
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.1), radius: 2, x: 0, y: 1)
    }
}

#Preview {
    DeckSelectionView()
        .environmentObject(AppModel())
}
