import SwiftUI

struct ProgressScreenView: View {
    @ObservedObject var engine: GameEngine

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: LRTheme.gutter) {
                Text("Progress")
                    .font(LRTheme.display())

                // Level ring card
                HStack(spacing: 16) {
                    ZStack {
                        Circle()
                            .stroke(LRTheme.border, lineWidth: 10)
                        Circle()
                            .trim(from: 0, to: engine.levelProgress)
                            .stroke(LRTheme.accent, style: StrokeStyle(lineWidth: 10, lineCap: .round))
                            .rotationEffect(.degrees(-90))
                        VStack(spacing: 2) {
                            Text("LV \(engine.level)")
                                .font(.headline.bold())
                            Text("\(Int(engine.levelProgress * 100))%")
                                .font(.caption2)
                                .foregroundStyle(LRTheme.textSecond)
                        }
                    }
                    .frame(width: 84, height: 84)

                    VStack(alignment: .leading, spacing: 6) {
                        Text("\(engine.totalXP) Total XP")
                            .font(LRTheme.title(20))
                        Text("\(engine.xpIntoCurrentLevel) / \(engine.xpNeededForNextLevel) XP to Level \(engine.level + 1)")
                            .font(.caption)
                            .foregroundStyle(LRTheme.textSecond)
                    }
                    Spacer()
                }
                .padding()
                .lrCard()

                // Stats grid
                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                    MetricBox(label: "CURRENT STREAK", value: "\(engine.streak)d", color: LRTheme.accent)
                    MetricBox(label: "BEST STREAK", value: "\(engine.bestStreak)d", color: LRTheme.success)
                    MetricBox(label: "COMPLETION", value: "\(Int(engine.completionRate * 100))%", color: .white)
                    MetricBox(label: "DAYS LEFT", value: "\(max(0, 90 - engine.currentDayIndex))", color: .white)
                }

                // 90-day heatmap
                VStack(alignment: .leading, spacing: 10) {
                    Text("90-DAY HEATMAP").lrCaptionStyle()
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 4), count: 11), spacing: 4) {
                        ForEach(engine.program.days) { day in
                            let doneCount = day.tasks.filter(\.isCompleted).count
                            RoundedRectangle(cornerRadius: 4)
                                .fill(doneCount == 0 ? LRTheme.border : LRTheme.accent.opacity(min(1.0, 0.35 + Double(doneCount) * 0.2)))
                                .frame(height: 22)
                        }
                    }
                }
                .padding()
                .lrCard()
            }
            .padding(LRTheme.screenPadding)
        }
        .background(LRTheme.canvas)
    }
}

private struct MetricBox: View {
    let label: String
    let value: String
    let color: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(label).lrCaptionStyle()
            Text(value)
                .font(LRTheme.display(26))
                .foregroundStyle(color)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .lrCard()
    }
}
