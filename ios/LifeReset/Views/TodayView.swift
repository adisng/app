import SwiftUI

struct TodayView: View {
    @ObservedObject var engine: GameEngine

    @State private var filter: TaskFilter = .todo
    @State private var showAddSheet = false
    @State private var newTaskTitle = ""
    @State private var selectedTaskId: UUID?

    enum TaskFilter: String, CaseIterable {
        case todo = "To-dos"
        case done = "Done"
        case skipped = "Skipped"
    }

    // Warm dark wooden-brutalist palette
    private let bgWood      = Color(hex: 0x0F0D0B)
    private let cardWood    = Color(hex: 0x1A1512)
    private let borderWood  = Color(hex: 0x352B23)
    private let doneBlue    = Color(hex: 0x2B7FFF)
    private let skipRed     = Color(hex: 0xE53935)
    private let flameOrange = Color(hex: 0xFF6A00)

    private var filteredTasks: [TaskItem] {
        switch filter {
        case .todo:    return engine.currentDay.tasks.filter { !$0.isCompleted && !$0.isSkipped }
        case .done:    return engine.currentDay.tasks.filter { $0.isCompleted }
        case .skipped: return engine.currentDay.tasks.filter { $0.isSkipped }
        }
    }

    private func count(for f: TaskFilter) -> Int {
        switch f {
        case .todo:    return engine.currentDay.tasks.filter { !$0.isCompleted && !$0.isSkipped }.count
        case .done:    return engine.currentDay.tasks.filter { $0.isCompleted }.count
        case .skipped: return engine.currentDay.tasks.filter { $0.isSkipped }.count
        }
    }

    var body: some View {
        ZStack {
            bgWood.ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 18) {
                    // Top status bar
                    HStack {
                        Image(systemName: "flame.fill")
                            .font(.title3.bold())
                            .foregroundStyle(flameOrange)

                        Spacer()

                        HStack(spacing: 12) {
                            Label("\(engine.streak)", systemImage: "flame.fill")
                                .foregroundStyle(flameOrange)
                            Label("\(engine.level)", systemImage: "trophy.fill")
                                .foregroundStyle(.white)
                            Label("\(engine.totalXP)", systemImage: "sparkles")
                                .foregroundStyle(.white)
                        }
                        .font(.caption.bold())
                        .padding(.horizontal, 12)
                        .padding(.vertical, 7)
                        .background(cardWood, in: Capsule())
                        .overlay(Capsule().stroke(borderWood, lineWidth: 1.5))
                    }

                    // Day header + stepper
                    HStack(alignment: .top) {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Day \(engine.currentDay.id)/90")
                                .font(.system(size: 36, weight: .black))
                                .foregroundStyle(.white)
                            Text("You're doing great. Keep going!")
                                .font(.subheadline)
                                .foregroundStyle(.white.opacity(0.62))
                        }

                        Spacer()

                        HStack(spacing: 8) {
                            Button {
                                if engine.currentDayIndex > 0 {
                                    engine.currentDayIndex -= 1
                                    selectedTaskId = nil
                                    LRHaptics.impact(.light)
                                }
                            } label: {
                                Image(systemName: "chevron.left")
                                    .font(.caption.bold())
                                    .foregroundStyle(.white)
                                    .frame(width: 34, height: 34)
                                    .background(cardWood, in: RoundedRectangle(cornerRadius: 8))
                                    .overlay(RoundedRectangle(cornerRadius: 8).stroke(borderWood, lineWidth: 1.5))
                            }

                            Button {
                                if engine.currentDayIndex < 89 {
                                    engine.currentDayIndex += 1
                                    selectedTaskId = nil
                                    LRHaptics.impact(.light)
                                }
                            } label: {
                                Image(systemName: "chevron.right")
                                    .font(.caption.bold())
                                    .foregroundStyle(.white)
                                    .frame(width: 34, height: 34)
                                    .background(cardWood, in: RoundedRectangle(cornerRadius: 8))
                                    .overlay(RoundedRectangle(cornerRadius: 8).stroke(borderWood, lineWidth: 1.5))
                            }
                        }
                        .padding(.top, 6)
                    }

                    // Daily progress bar
                    let dayTotal = max(1, engine.currentDay.tasks.count)
                    let dayDone = engine.currentDay.tasks.filter(\.isCompleted).count
                    VStack(alignment: .leading, spacing: 6) {
                        HStack {
                            Text("TODAY'S PROGRESS")
                                .font(.system(size: 10, weight: .bold))
                                .tracking(0.8)
                                .foregroundStyle(.white.opacity(0.55))
                            Spacer()
                            Text("\(dayDone)/\(engine.currentDay.tasks.count) done")
                                .font(.caption2.bold())
                                .foregroundStyle(flameOrange)
                        }
                        ProgressView(value: Double(dayDone), total: Double(dayTotal))
                            .tint(flameOrange)
                    }
                    .padding(12)
                    .background(cardWood, in: RoundedRectangle(cornerRadius: 12))
                    .overlay(RoundedRectangle(cornerRadius: 12).stroke(borderWood, lineWidth: 1.5))

                    // Quick Trackers row
                    HStack(spacing: 10) {
                        Button {
                            engine.waterGlasses += 1
                            engine.addXP(5)
                        } label: {
                            VStack(alignment: .leading, spacing: 6) {
                                HStack {
                                    Image(systemName: "drop.fill").foregroundStyle(.cyan)
                                    Spacer()
                                    Text("+5 XP")
                                        .font(.system(size: 9, weight: .black))
                                        .foregroundStyle(.cyan)
                                }
                                Text("\(engine.waterGlasses)/\(engine.waterGoal)")
                                    .font(.system(size: 20, weight: .black))
                                    .foregroundStyle(.white)
                                Text("WATER +1")
                                    .font(.system(size: 9, weight: .bold))
                                    .foregroundStyle(.white.opacity(0.55))
                            }
                            .padding(12)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(cardWood, in: RoundedRectangle(cornerRadius: 12))
                            .overlay(RoundedRectangle(cornerRadius: 12).stroke(borderWood, lineWidth: 1.5))
                        }

                        VStack(alignment: .leading, spacing: 6) {
                            Image(systemName: "moon.stars.fill").foregroundStyle(.purple)
                            Text(String(format: "%.1fh", engine.sleepHours))
                                .font(.system(size: 20, weight: .black))
                                .foregroundStyle(.white)
                            Text("SLEEP")
                                .font(.system(size: 9, weight: .bold))
                                .foregroundStyle(.white.opacity(0.55))
                        }
                        .padding(12)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(cardWood, in: RoundedRectangle(cornerRadius: 12))
                        .overlay(RoundedRectangle(cornerRadius: 12).stroke(borderWood, lineWidth: 1.5))

                        VStack(alignment: .leading, spacing: 6) {
                            Image(systemName: "scalemass.fill").foregroundStyle(flameOrange)
                            Text(String(format: "%.1f", engine.weightKg))
                                .font(.system(size: 20, weight: .black))
                                .foregroundStyle(.white)
                            Text("KG")
                                .font(.system(size: 9, weight: .bold))
                                .foregroundStyle(.white.opacity(0.55))
                        }
                        .padding(12)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(cardWood, in: RoundedRectangle(cornerRadius: 12))
                        .overlay(RoundedRectangle(cornerRadius: 12).stroke(borderWood, lineWidth: 1.5))
                    }

                    // Segmented tabs + Add button
                    HStack(spacing: 8) {
                        ForEach(TaskFilter.allCases, id: \.self) { tab in
                            let active = filter == tab
                            Button {
                                withAnimation(.easeOut(duration: 0.18)) { filter = tab }
                                LRHaptics.impact(.light)
                            } label: {
                                HStack(spacing: 4) {
                                    Text(tab.rawValue)
                                    Text("\(count(for: tab))")
                                        .font(.caption2.bold())
                                        .opacity(0.75)
                                }
                                .font(.subheadline.weight(.bold))
                                .padding(.horizontal, 12)
                                .padding(.vertical, 8)
                                .background(active ? Color.white : cardWood, in: RoundedRectangle(cornerRadius: 8))
                                .foregroundStyle(active ? Color.black : Color.white.opacity(0.75))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 8)
                                        .stroke(active ? Color.white : borderWood, lineWidth: 1.5)
                                )
                            }
                        }

                        Spacer()

                        Button {
                            showAddSheet = true
                            LRHaptics.impact(.light)
                        } label: {
                            Image(systemName: "plus")
                                .font(.headline.bold())
                                .foregroundStyle(.white)
                                .frame(width: 36, height: 36)
                                .background(cardWood, in: RoundedRectangle(cornerRadius: 8))
                                .overlay(RoundedRectangle(cornerRadius: 8).stroke(borderWood, lineWidth: 1.5))
                        }
                        .accessibilityLabel("Add task")
                    }

                    // Brutalist task cards
                    if filteredTasks.isEmpty {
                        VStack(spacing: 8) {
                            Image(systemName: filter == .done ? "checkmark.seal.fill" : "sparkles")
                                .font(.title2)
                                .foregroundStyle(flameOrange)
                            Text("Nothing in \(filter.rawValue) yet.")
                                .font(.subheadline.weight(.semibold))
                                .foregroundStyle(.white.opacity(0.7))
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 36)
                        .background(cardWood, in: RoundedRectangle(cornerRadius: 14))
                        .overlay(RoundedRectangle(cornerRadius: 14).stroke(borderWood, lineWidth: 1.5))
                    } else {
                        VStack(spacing: 12) {
                            ForEach(filteredTasks) { task in
                                BrutalistTaskRow(
                                    task: task,
                                    streak: engine.streak,
                                    isExpanded: selectedTaskId == task.id || filter == .todo && task.id == filteredTasks.first?.id,
                                    cardBg: cardWood,
                                    border: borderWood,
                                    doneBlue: doneBlue,
                                    skipRed: skipRed,
                                    flameOrange: flameOrange,
                                    onTapCard: {
                                        withAnimation(.easeOut(duration: 0.18)) {
                                            selectedTaskId = (selectedTaskId == task.id) ? nil : task.id
                                        }
                                    },
                                    onDone: { engine.toggleTask(task.id) },
                                    onSkip: { engine.skipTask(task.id) },
                                    onRemove: { engine.removeRecurringTask(title: task.title) }
                                )
                            }
                        }
                    }
                }
                .padding(.horizontal, 18)
                .padding(.top, 10)
                .padding(.bottom, 24)
            }
        }
        .sheet(isPresented: $showAddSheet) {
            NavigationStack {
                VStack(spacing: 16) {
                    TextField("New task (e.g. Read 10 pages)", text: $newTaskTitle)
                        .padding()
                        .background(cardWood, in: RoundedRectangle(cornerRadius: 12))
                        .overlay(RoundedRectangle(cornerRadius: 12).stroke(borderWood, lineWidth: 1.5))
                        .foregroundStyle(.white)

                    Button("Add Task") {
                        engine.addQuickTask(title: newTaskTitle)
                        newTaskTitle = ""
                        showAddSheet = false
                    }
                    .buttonStyle(LRPrimaryButtonStyle())

                    Spacer()
                }
                .padding()
                .background(bgWood)
                .navigationTitle("Add Quest")
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("Cancel") { showAddSheet = false }
                    }
                }
            }
            .preferredColorScheme(.dark)
            .presentationDetents([.height(260)])
        }
    }
}

private struct BrutalistTaskRow: View {
    let task: TaskItem
    let streak: Int
    let isExpanded: Bool
    let cardBg: Color
    let border: Color
    let doneBlue: Color
    let skipRed: Color
    let flameOrange: Color
    let onTapCard: () -> Void
    let onDone: () -> Void
    let onSkip: () -> Void
    let onRemove: () -> Void

    var body: some View {
        HStack(spacing: 10) {
            if isExpanded && !task.isCompleted && !task.isSkipped {
                VStack(spacing: 8) {
                    Button(action: onDone) {
                        Label("Done", systemImage: "checkmark")
                            .font(.subheadline.weight(.black))
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity, minHeight: 50)
                            .background(doneBlue, in: RoundedRectangle(cornerRadius: 10))
                    }
                    Button(action: onSkip) {
                        Text("Skip")
                            .font(.subheadline.weight(.black))
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity, minHeight: 46)
                            .background(skipRed, in: RoundedRectangle(cornerRadius: 10))
                    }
                }
                .frame(width: 112)
            }

            Button(action: onTapCard) {
                VStack(alignment: .leading, spacing: 10) {
                    HStack {
                        HStack(spacing: 4) {
                            Image(systemName: "flame.fill")
                                .font(.caption2)
                                .foregroundStyle(flameOrange)
                            Text("\(streak)d")
                                .font(.caption2.bold())
                                .foregroundStyle(.white)
                        }
                        .padding(.horizontal, 8)
                        .padding(.vertical, 3)
                        .background(Color.black.opacity(0.45), in: Capsule())

                        Spacer()

                        if task.isKeystone {
                            Text("2× XP")
                                .font(.caption2.bold())
                                .foregroundStyle(flameOrange)
                                .padding(.horizontal, 7)
                                .padding(.vertical, 2)
                                .background(flameOrange.opacity(0.18), in: Capsule())
                        }
                    }

                    Text(task.title)
                        .font(.system(size: 19, weight: .black))
                        .foregroundStyle(.white)
                        .multilineTextAlignment(.leading)

                    HStack(spacing: 12) {
                        Label("Everyday", systemImage: "repeat")
                        Label("\(task.durationMinutes)m", systemImage: "chart.bar.fill")
                        Text("+\(task.xpReward) XP")
                            .foregroundStyle(flameOrange)
                    }
                    .font(.caption2.bold())
                    .foregroundStyle(.white.opacity(0.65))
                }
                .padding(14)
                .frame(maxWidth: .infinity, minHeight: 104, alignment: .leading)
                .background(
                    LinearGradient(
                        colors: [Color(hex: 0x261E18), cardBg],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    in: RoundedRectangle(cornerRadius: 14)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 14)
                        .stroke(task.isCompleted ? Color(hex: 0x2ECC71) : border, lineWidth: 1.5)
                )
            }
            .buttonStyle(.plain)
            .contextMenu {
                Button("Remove Daily Goal", systemImage: "trash", role: .destructive) {
                    onRemove()
                }
            }
        }
    }
}
