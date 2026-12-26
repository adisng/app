import SwiftUI

struct TodayView: View {
    let cards: [MotivationalCard]
    let tips: [InsightTip]
    let courseCount: Int
    let bookCount: Int

    @State private var cardIndex: Int = 0

    private var currentCard: MotivationalCard? {
        guard !cards.isEmpty else { return nil }
        return cards[cardIndex % cards.count]
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    if let card = currentCard {
                        VStack(alignment: .leading, spacing: 12) {
                            HStack {
                                Text("DAILY CARD")
                                    .font(.caption.bold())
                                    .foregroundStyle(.secondary)
                                Spacer()
                                if let rarity = card.rarity {
                                    Text(rarity.uppercased())
                                        .font(.caption2.bold())
                                        .padding(.horizontal, 8)
                                        .padding(.vertical, 3)
                                        .background(.tint.opacity(0.15), in: Capsule())
                                }
                            }

                            Text(card.content)
                                .font(.title3.weight(.medium))

                            if let author = card.author, !author.isEmpty {
                                Text("— \(author)")
                                    .font(.subheadline)
                                    .foregroundStyle(.secondary)
                            }

                            Button("Next Card") {
                                cardIndex = (cardIndex + 1) % max(cards.count, 1)
                            }
                            .buttonStyle(.borderedProminent)
                            .controlSize(.small)
                        }
                        .padding()
                        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 16))
                    }

                    HStack(spacing: 12) {
                        StatTile(title: "Courses", value: "\(courseCount)", icon: "graduationcap")
                        StatTile(title: "Books", value: "\(bookCount)", icon: "book")
                    }

                    if !tips.isEmpty {
                        VStack(alignment: .leading, spacing: 10) {
                            Text("Insight Tips")
                                .font(.headline)

                            ForEach(tips.prefix(3)) { tip in
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(tip.payload?.title ?? tip.category ?? "Tip")
                                        .font(.subheadline.bold())
                                    if let body = tip.payload?.body ?? tip.payload?.message {
                                        Text(body)
                                            .font(.footnote)
                                            .foregroundStyle(.secondary)
                                    }
                                }
                                .padding()
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .background(.secondary.opacity(0.08), in: RoundedRectangle(cornerRadius: 12))
                            }
                        }
                    }
                }
                .padding()
            }
            .navigationTitle("Life Reset")
        }
    }
}

private struct StatTile: View {
    let title: String
    let value: String
    let icon: String

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Image(systemName: icon)
                .font(.headline)
                .foregroundStyle(.tint)
            Text(value)
                .font(.title2.bold())
            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(.secondary.opacity(0.08), in: RoundedRectangle(cornerRadius: 14))
    }
}
