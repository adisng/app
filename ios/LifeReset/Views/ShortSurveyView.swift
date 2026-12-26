import SwiftUI

struct ShortSurveyView: View {
    let userName: String
    let onComplete: (_ goals: [GoalCategory], _ selectedTasks: [String], _ selectedHobbies: [String], _ difficulty: Difficulty) -> Void

    @State private var step = 0
    @State private var selectedGoals: Set<GoalCategory> = [.fitness, .mind, .focus]
    @State private var selectedTasks: Set<String> = ["10-min walk", "Drink 8 glasses of water", "Read 10 pages"]
    @State private var selectedHobbies: Set<String> = ["Reading", "Working out"]
    @State private var customInput = ""
    @State private var difficulty: Difficulty = .normal

    private let taskPresets = [
        "10-min walk", "Drink 8 glasses of water", "Read 10 pages",
        "25-min deep work", "5-min meditation", "Write 3 gratitudes",
        "No phone first 30m", "20 push-ups", "Sleep by 11 PM"
    ]

    private let hobbyPresets = [
        "Reading", "Working out", "Drawing", "Cooking",
        "Music / Guitar", "Photography", "Journaling", "Running", "Coding"
    ]

    var body: some View {
        ZStack {
            LRTheme.canvas.ignoresSafeArea()

            VStack(spacing: 0) {
                HStack(spacing: 12) {
                    if step > 0 {
                        Button {
                            withAnimation(.easeOut(duration: 0.2)) { step -= 1 }
                        } label: {
                            Image(systemName: "chevron.left")
                                .foregroundStyle(.white)
                                .frame(width: 36, height: 36)
                                .lrCard(radius: 10)
                        }
                    } else {
                        Spacer().frame(width: 36)
                    }
                    ProgressView(value: Double(step + 1), total: 3)
                        .tint(LRTheme.accent)
                    Text("\(step + 1)/3")
                        .font(.caption.bold())
                        .foregroundStyle(LRTheme.textSecond)
                }
                .padding(.horizontal, LRTheme.screenPadding)
                .padding(.top, 12)

                ScrollView {
                    VStack(alignment: .leading, spacing: 20) {
                        if step == 0 {
                            Text("Hey \(userName)!")
                                .font(LRTheme.display(30))
                            Text("What do you want to focus on?")
                                .foregroundStyle(LRTheme.textSecond)

                            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                                ForEach(GoalCategory.allCases) { goal in
                                    let active = selectedGoals.contains(goal)
                                    Button {
                                        if active { selectedGoals.remove(goal) } else { selectedGoals.insert(goal) }
                                        LRHaptics.impact(.light)
                                    } label: {
                                        HStack(spacing: 8) {
                                            Image(systemName: goal.icon)
                                                .foregroundStyle(active ? LRTheme.accent : LRTheme.textSecond)
                                            Text(goal.title)
                                                .font(.subheadline.weight(.semibold))
                                                .foregroundStyle(.white)
                                            Spacer()
                                        }
                                        .padding()
                                        .lrCard(
                                            border: active ? LRTheme.accent : LRTheme.border,
                                            background: active ? LRTheme.accentDim : LRTheme.card
                                        )
                                    }
                                }
                            }
                        } else if step == 1 {
                            Text("Pick tasks & hobbies")
                                .font(LRTheme.display(28))
                            Text("Choose what you want to build into your daily routine.")
                                .foregroundStyle(LRTheme.textSecond)

                            Text("DAILY TASKS").lrCaptionStyle()
                            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                                ForEach(taskPresets, id: \.self) { task in
                                    ToggleChip(title: task, isSelected: selectedTasks.contains(task)) {
                                        if selectedTasks.contains(task) { selectedTasks.remove(task) }
                                        else { selectedTasks.insert(task) }
                                    }
                                }
                            }

                            Text("HOBBIES TO BUILD").lrCaptionStyle()
                            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                                ForEach(hobbyPresets, id: \.self) { hobby in
                                    ToggleChip(title: hobby, isSelected: selectedHobbies.contains(hobby)) {
                                        if selectedHobbies.contains(hobby) { selectedHobbies.remove(hobby) }
                                        else { selectedHobbies.insert(hobby) }
                                    }
                                }
                            }

                            HStack(spacing: 8) {
                                TextField("Add custom task or hobby...", text: $customInput)
                                    .padding(12)
                                    .lrCard()
                                    .foregroundStyle(.white)
                                Button("Add") {
                                    let t = customInput.trimmingCharacters(in: .whitespacesAndNewlines)
                                    guard !t.isEmpty else { return }
                                    selectedTasks.insert(t)
                                    customInput = ""
                                    LRHaptics.impact(.light)
                                }
                                .buttonStyle(.borderedProminent)
                                .tint(LRTheme.accent)
                            }
                        } else {
                            Text("Pick your pace")
                                .font(LRTheme.display(28))
                            ForEach(Difficulty.allCases) { level in
                                Button {
                                    difficulty = level
                                    LRHaptics.impact(.medium)
                                } label: {
                                    HStack {
                                        VStack(alignment: .leading, spacing: 4) {
                                            Text(level.title).font(.headline).foregroundStyle(.white)
                                            Text(level.subtitle).font(.caption).foregroundStyle(LRTheme.textSecond)
                                        }
                                        Spacer()
                                        if difficulty == level {
                                            Image(systemName: "checkmark.circle.fill").foregroundStyle(LRTheme.accent)
                                        }
                                    }
                                    .padding()
                                    .lrCard(
                                        border: difficulty == level ? LRTheme.accent : LRTheme.border,
                                        background: difficulty == level ? LRTheme.accentDim : LRTheme.card
                                    )
                                }
                            }
                        }
                    }
                    .padding(LRTheme.screenPadding)
                }

                Button(step == 2 ? "Start My Reset" : "Continue") {
                    LRHaptics.impact(.medium)
                    if step < 2 {
                        withAnimation(.easeOut(duration: 0.2)) { step += 1 }
                    } else {
                        onComplete(Array(selectedGoals), Array(selectedTasks), Array(selectedHobbies), difficulty)
                    }
                }
                .buttonStyle(LRPrimaryButtonStyle())
                .padding(.horizontal, LRTheme.screenPadding)
                .padding(.bottom, 20)
            }
        }
        .preferredColorScheme(.dark)
    }
}

private struct ToggleChip: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button {
            action()
            LRHaptics.impact(.light)
        } label: {
            Text(title)
                .font(.caption.weight(.semibold))
                .foregroundStyle(.white)
                .multilineTextAlignment(.center)
                .frame(maxWidth: .infinity, minHeight: 44)
                .padding(.horizontal, 8)
                .lrCard(
                    radius: 12,
                    border: isSelected ? LRTheme.accent : LRTheme.border,
                    background: isSelected ? LRTheme.accentDim : LRTheme.card
                )
        }
    }
}
