import SwiftUI

struct OnboardingView: View {
    let onComplete: (Program) -> Void

    @State private var step = 0
    @State private var name = ""
    @State private var avatarEmoji = "🔥"
    @State private var selectedGoals: Set<GoalCategory> = [.fitness, .mind, .focus]
    @State private var routineLevel = "Inconsistent"
    @State private var wakeTime = "07:00"
    @State private var sleepTime = "23:00"
    @State private var difficulty: Difficulty = .normal
    @State private var blockedApps: Set<String> = ["Instagram", "TikTok"]
    @State private var buildProgress: Double = 0

    private let totalSteps = 8
    private let avatars = ["🔥", "⚡", "🦁", "🌙", "💎", "🚀"]
    private let routines = ["Starting from zero", "Inconsistent", "Somewhat structured", "Already disciplined"]
    private let appChoices = ["Instagram", "TikTok", "YouTube", "X / Twitter", "Reddit", "Snapchat"]

    var body: some View {
        ZStack {
            LRTheme.canvas.ignoresSafeArea()

            VStack(spacing: 0) {
                // Top progress bar + back
                HStack(spacing: 12) {
                    if step > 0 && step < 7 {
                        Button {
                            LRHaptics.impact(.light)
                            withAnimation(.easeOut(duration: 0.2)) { step -= 1 }
                        } label: {
                            Image(systemName: "chevron.left")
                                .font(.headline)
                                .foregroundStyle(.white)
                                .frame(width: 36, height: 36)
                                .lrCard(radius: 10)
                        }
                        .accessibilityLabel("Back")
                    } else {
                        Spacer().frame(width: 36)
                    }

                    ProgressView(value: Double(step + 1), total: Double(totalSteps))
                        .tint(LRTheme.accent)

                    Text("\(step + 1)/\(totalSteps)")
                        .font(.caption.bold())
                        .foregroundStyle(LRTheme.textSecond)
                }
                .padding(.horizontal, LRTheme.screenPadding)
                .padding(.top, 12)

                // Step content
                ScrollView {
                    VStack(alignment: .leading, spacing: 20) {
                        stepContent
                    }
                    .padding(LRTheme.screenPadding)
                }

                // Primary CTA
                if step < 7 {
                    Button(step == 6 ? "Build My 66-Day Plan" : "Continue") {
                        LRHaptics.impact(.medium)
                        withAnimation(.easeOut(duration: 0.2)) {
                            step += 1
                            if step == 7 { startBuilding() }
                        }
                    }
                    .buttonStyle(LRPrimaryButtonStyle())
                    .padding(.horizontal, LRTheme.screenPadding)
                    .padding(.bottom, 20)
                }
            }
        }
        .preferredColorScheme(.dark)
    }

    @ViewBuilder
    private var stepContent: some View {
        switch step {
        case 0:
            Text("What should we call you?")
                .font(LRTheme.display(28))
            TextField("Your name", text: $name)
                .padding()
                .lrCard()
                .foregroundStyle(.white)
            Text("PICK AN AVATAR").lrCaptionStyle()
            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 3), spacing: 12) {
                ForEach(avatars, id: \.self) { emoji in
                    Button {
                        avatarEmoji = emoji
                        LRHaptics.impact(.light)
                    } label: {
                        Text(emoji)
                            .font(.largeTitle)
                            .frame(maxWidth: .infinity, minHeight: 68)
                            .lrCard(
                                border: avatarEmoji == emoji ? LRTheme.accent : LRTheme.border,
                                background: avatarEmoji == emoji ? LRTheme.accentDim : LRTheme.card
                            )
                    }
                }
            }

        case 1:
            Text("What are your goals?")
                .font(LRTheme.display(28))
            Text("Pick all that apply.")
                .foregroundStyle(LRTheme.textSecond)
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                ForEach(GoalCategory.allCases) { goal in
                    let active = selectedGoals.contains(goal)
                    Button {
                        if active { selectedGoals.remove(goal) } else { selectedGoals.insert(goal) }
                        LRHaptics.impact(.light)
                    } label: {
                        HStack(spacing: 10) {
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

        case 2:
            Text("How's your current routine?")
                .font(LRTheme.display(28))
            ForEach(routines, id: \.self) { option in
                Button {
                    routineLevel = option
                    LRHaptics.impact(.light)
                } label: {
                    HStack {
                        Text(option).font(.body.weight(.medium)).foregroundStyle(.white)
                        Spacer()
                        if routineLevel == option {
                            Image(systemName: "checkmark.circle.fill").foregroundStyle(LRTheme.accent)
                        }
                    }
                    .padding()
                    .lrCard(
                        border: routineLevel == option ? LRTheme.accent : LRTheme.border,
                        background: routineLevel == option ? LRTheme.accentDim : LRTheme.card
                    )
                }
            }

        case 3:
            Text("Wake & sleep schedule")
                .font(LRTheme.display(28))
            VStack(spacing: 12) {
                HStack {
                    Label("Wake up", systemImage: "sun.max.fill").foregroundStyle(LRTheme.accent)
                    Spacer()
                    TextField("07:00", text: $wakeTime)
                        .multilineTextAlignment(.trailing)
                        .frame(width: 90)
                }
                .padding()
                .lrCard()

                HStack {
                    Label("Sleep", systemImage: "moon.fill").foregroundStyle(.purple)
                    Spacer()
                    TextField("23:00", text: $sleepTime)
                        .multilineTextAlignment(.trailing)
                        .frame(width: 90)
                }
                .padding()
                .lrCard()
            }

        case 4:
            Text("Choose your difficulty")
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

        case 5:
            Text("Which apps distract you?")
                .font(LRTheme.display(28))
            ForEach(appChoices, id: \.self) { app in
                let active = blockedApps.contains(app)
                Button {
                    if active { blockedApps.remove(app) } else { blockedApps.insert(app) }
                    LRHaptics.impact(.light)
                } label: {
                    HStack {
                        Text(app).foregroundStyle(.white)
                        Spacer()
                        Image(systemName: active ? "shield.fill" : "shield")
                            .foregroundStyle(active ? LRTheme.accent : LRTheme.textDisabled)
                    }
                    .padding()
                    .lrCard(border: active ? LRTheme.accent : LRTheme.border)
                }
            }

        case 6:
            Text("Permissions")
                .font(LRTheme.display(28))
            Text("Enable these anytime in Profile or Settings.")
                .foregroundStyle(LRTheme.textSecond)
            PermissionRow(icon: "bell.badge.fill", title: "Notifications", detail: "Daily reminders & partner chat pings")
            PermissionRow(icon: "heart.fill", title: "HealthKit", detail: "Steps, sleep, exercise & distance")
            PermissionRow(icon: "hourglass", title: "Screen Time", detail: "Focus blocking (optional)")

        default:
            VStack(spacing: 20) {
                Spacer(minLength: 80)
                Text("Building your 66-day plan")
                    .font(LRTheme.title(24))
                    .multilineTextAlignment(.center)
                ProgressView(value: buildProgress)
                    .tint(LRTheme.accent)
                Text("\(Int(buildProgress * 100))%")
                    .font(LRTheme.display(36))
                    .foregroundStyle(LRTheme.accent)
            }
            .frame(maxWidth: .infinity)
        }
    }

    private func startBuilding() {
        Timer.scheduledTimer(withTimeInterval: 0.05, repeats: true) { timer in
            buildProgress = min(1.0, buildProgress + 0.04)
            if buildProgress >= 1.0 {
                timer.invalidate()
                LRHaptics.success()
                let profile = UserProfile(
                    name: name.trimmingCharacters(in: .whitespaces).isEmpty ? "You" : name,
                    avatarEmoji: avatarEmoji,
                    goals: Array(selectedGoals),
                    routineLevel: routineLevel,
                    wakeTime: wakeTime,
                    sleepTime: sleepTime,
                    difficulty: difficulty,
                    blockedApps: Array(blockedApps)
                )
                onComplete(ProgramGenerator.generate(for: profile))
            }
        }
    }
}

private struct PermissionRow: View {
    let icon: String
    let title: String
    let detail: String

    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundStyle(LRTheme.accent)
                .frame(width: 40, height: 40)
                .background(LRTheme.accentDim, in: RoundedRectangle(cornerRadius: 10))
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(.headline).foregroundStyle(.white)
                Text(detail).font(.caption).foregroundStyle(LRTheme.textSecond)
            }
            Spacer()
        }
        .padding()
        .lrCard()
    }
}
