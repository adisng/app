import SwiftUI

struct JourneyView: View {
    @ObservedObject var engine: GameEngine
    @State private var expandedDayId: Int = 1
    @State private var loggedDayIds: Set<Int> = []
    @State private var savedBannerDay: Int?

    private let moods = ["😊", "😐", "😔", "😡", "🤩", "😴"]
    private let bgWood = Color(hex: 0x0F0D0B)
    private let cardWood = Color(hex: 0x1A1512)
    private let borderWood = Color(hex: 0x352B23)

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 0) {
                HStack(alignment: .bottom) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Journey")
                            .font(.system(size: 34, weight: .black))
                            .foregroundStyle(.white)
                        Text("\(loggedDayIds.count)/90 days logged")
                            .font(.caption.bold())
                            .foregroundStyle(.white.opacity(0.55))
                    }
                    Spacer()
                    Button("Jump to Today") {
                        withAnimation(.easeOut(duration: 0.2)) {
                            expandedDayId = engine.currentDay.id
                        }
                        LRHaptics.impact(.light)
                    }
                    .font(.caption.bold())
                    .foregroundStyle(LRTheme.accent)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 7)
                    .background(LRTheme.accentDim, in: Capsule())
                }
                .padding(.bottom, 18)

                ForEach(engine.program.days) { day in
                    let isLogged = loggedDayIds.contains(day.id)
                    let isDone = isLogged || day.tasks.contains(where: \.isCompleted)
                    let isExpanded = expandedDayId == day.id

                    HStack(alignment: .top, spacing: 14) {
                        // Timeline rail
                        VStack(spacing: 0) {
                            ZStack {
                                RoundedRectangle(cornerRadius: 12)
                                    .fill(isDone ? LRTheme.accent : cardWood)
                                    .frame(width: 42, height: 42)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 12)
                                            .stroke(isDone ? LRTheme.accent : borderWood, lineWidth: 1.5)
                                    )
                                Image(systemName: day.isMilestone ? "gift.fill" : (isLogged ? "checkmark" : (day.isRestDay ? "leaf.fill" : "sunrise.fill")))
                                    .font(.subheadline.bold())
                                    .foregroundStyle(isDone ? .white : LRTheme.textSecond)
                            }
                            Rectangle()
                                .fill(isDone ? LRTheme.accent : borderWood)
                                .frame(width: 2)
                                .frame(minHeight: isExpanded ? 320 : 28)
                        }

                        // Day content
                        VStack(alignment: .leading, spacing: 12) {
                            Button {
                                withAnimation(.easeOut(duration: 0.2)) {
                                    expandedDayId = isExpanded ? -1 : day.id
                                }
                                LRHaptics.impact(.light)
                            } label: {
                                HStack {
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(day.date, style: .date)
                                            .font(.caption)
                                            .foregroundStyle(.white.opacity(0.5))
                                        Text("Day \(day.id)\(day.isMilestone ? " · Milestone" : "")\(day.isRestDay ? " · Rest" : "")")
                                            .font(.system(size: 20, weight: .black))
                                            .foregroundStyle(isDone ? .white : .white.opacity(0.75))
                                    }
                                    Spacer()
                                    if isLogged {
                                        Text("Logged ✓")
                                            .font(.caption2.bold())
                                            .foregroundStyle(LRTheme.success)
                                            .padding(.horizontal, 8)
                                            .padding(.vertical, 4)
                                            .background(LRTheme.success.opacity(0.16), in: Capsule())
                                    } else if let mood = day.moodEmoji {
                                        Text(mood).font(.title3)
                                    }
                                    Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
                                        .font(.caption.bold())
                                        .foregroundStyle(.white.opacity(0.4))
                                }
                            }

                            if isExpanded {
                                // Mood picker
                                VStack(alignment: .leading, spacing: 8) {
                                    Text("HOW ARE YOU FEELING?").lrCaptionStyle()
                                    HStack(spacing: 8) {
                                        ForEach(moods, id: \.self) { emoji in
                                            let selected = day.moodEmoji == emoji
                                            Button {
                                                engine.setMood(forDay: day.id, emoji: emoji)
                                            } label: {
                                                Text(emoji)
                                                    .font(.title3)
                                                    .frame(maxWidth: .infinity, minHeight: 42)
                                                    .background(selected ? LRTheme.accentDim : bgWood, in: RoundedRectangle(cornerRadius: 10))
                                                    .overlay(RoundedRectangle(cornerRadius: 10).stroke(selected ? LRTheme.accent : borderWood, lineWidth: 1.5))
                                            }
                                        }
                                    }
                                }
                                .padding(14)
                                .background(cardWood, in: RoundedRectangle(cornerRadius: 14))
                                .overlay(RoundedRectangle(cornerRadius: 14).stroke(borderWood, lineWidth: 1.5))

                                // Task icon grid
                                VStack(alignment: .leading, spacing: 8) {
                                    Text("TASKS (\(day.tasks.filter(\.isCompleted).count)/\(day.tasks.count))").lrCaptionStyle()
                                    HStack(spacing: 8) {
                                        ForEach(day.tasks) { task in
                                            Image(systemName: task.icon)
                                                .font(.subheadline)
                                                .foregroundStyle(task.isCompleted ? .white : LRTheme.textSecond)
                                                .frame(width: 42, height: 42)
                                                .background(task.isCompleted ? LRTheme.accent : bgWood, in: RoundedRectangle(cornerRadius: 10))
                                                .overlay(RoundedRectangle(cornerRadius: 10).stroke(task.isCompleted ? LRTheme.accent : borderWood, lineWidth: 1.5))
                                        }
                                    }
                                }
                                .padding(14)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .background(cardWood, in: RoundedRectangle(cornerRadius: 14))
                                .overlay(RoundedRectangle(cornerRadius: 14).stroke(borderWood, lineWidth: 1.5))

                                // Journal input
                                VStack(alignment: .leading, spacing: 6) {
                                    Text("LOG YOUR DAY").lrCaptionStyle()
                                    TextField(
                                        "3 things I'm grateful for today...",
                                        text: Binding(
                                            get: { day.journalText },
                                            set: { engine.setJournal(forDay: day.id, text: $0) }
                                        ),
                                        axis: .vertical
                                    )
                                    .lineLimit(3...6)
                                    .font(LRTheme.body)
                                    .foregroundStyle(.white)
                                }
                                .padding(14)
                                .background(cardWood, in: RoundedRectangle(cornerRadius: 14))
                                .overlay(RoundedRectangle(cornerRadius: 14).stroke(borderWood, lineWidth: 1.5))

                                // Submit Day Log button
                                Button {
                                    let wasLogged = loggedDayIds.contains(day.id)
                                    loggedDayIds.insert(day.id)
                                    if !wasLogged {
                                        engine.addXP(15)
                                    } else {
                                        LRHaptics.success()
                                    }
                                    withAnimation(.easeOut(duration: 0.2)) {
                                        savedBannerDay = day.id
                                    }
                                    DispatchQueue.main.asyncAfter(deadline: .now() + 1.6) {
                                        withAnimation(.easeOut(duration: 0.2)) {
                                            if savedBannerDay == day.id { savedBannerDay = nil }
                                        }
                                    }
                                } label: {
                                    HStack(spacing: 8) {
                                        Image(systemName: isLogged ? "checkmark.circle.fill" : "paperplane.fill")
                                        Text(isLogged ? "Update Day Log" : "Submit Day Log (+15 XP)")
                                    }
                                    .font(.subheadline.weight(.black))
                                    .foregroundStyle(.white)
                                    .frame(maxWidth: .infinity, minHeight: 50)
                                    .background(isLogged ? LRTheme.success : LRTheme.accent, in: RoundedRectangle(cornerRadius: 12))
                                }

                                if savedBannerDay == day.id {
                                    Text("Day \(day.id) saved!")
                                        .font(.caption.bold())
                                        .foregroundStyle(LRTheme.success)
                                }
                            }
                        }
                        .padding(.bottom, 18)
                    }
                }
            }
            .padding(.horizontal, 18)
            .padding(.top, 10)
            .padding(.bottom, 24)
        }
        .background(bgWood)
        .onAppear {
            expandedDayId = engine.currentDay.id
        }
    }
}
