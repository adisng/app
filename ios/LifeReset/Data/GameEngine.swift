import Foundation
import SwiftUI

@MainActor
final class GameEngine: ObservableObject {
    @Published var program: Program
    @Published var currentDayIndex: Int = 0 // 0...65
    @Published var totalXP: Int = 0
    @Published var streak: Int = 0
    @Published var bestStreak: Int = 0
    @Published var penaltyCount: Int = 0
    @Published var lastXPToast: Int?

    // 2-user personal state (You & Partner)
    @Published var partnerName: String = "Tansi"
    @Published var partnerXP: Int = 0
    @Published var partnerStreak: Int = 0
    @Published var partnerTodayXP: Int = 0

    // Trackers
    @Published var waterGlasses: Int = 0
    @Published var waterGoal: Int = 8
    @Published var sleepHours: Double = 0
    @Published var weightKg: Double = 0
    @Published var mealsLogged: [String] = []

    var level: Int {
        var lvl = 1
        var remaining = totalXP
        while remaining >= Self.xpForLevel(lvl) {
            remaining -= Self.xpForLevel(lvl)
            lvl += 1
        }
        return lvl
    }

    var xpIntoCurrentLevel: Int {
        var lvl = 1
        var remaining = totalXP
        while remaining >= Self.xpForLevel(lvl) {
            remaining -= Self.xpForLevel(lvl)
            lvl += 1
        }
        return remaining
    }

    var xpNeededForNextLevel: Int {
        Self.xpForLevel(level)
    }

    var levelProgress: Double {
        guard xpNeededForNextLevel > 0 else { return 0 }
        return Double(xpIntoCurrentLevel) / Double(xpNeededForNextLevel)
    }

    static func xpForLevel(_ n: Int) -> Int {
        100 + (n - 1) * 75
    }

    var currentDay: ProgramDay {
        get { program.days[min(max(0, currentDayIndex), program.days.count - 1)] }
        set {
            let idx = min(max(0, currentDayIndex), program.days.count - 1)
            program.days[idx] = newValue
        }
    }

    var completedTasksTotal: Int {
        program.days.flatMap(\.tasks).filter(\.isCompleted).count
    }

    var totalTasksCount: Int {
        program.days.flatMap(\.tasks).count
    }

    var completionRate: Double {
        guard totalTasksCount > 0 else { return 0 }
        return Double(completedTasksTotal) / Double(totalTasksCount)
    }

    var todayXP: Int {
        currentDay.tasks.filter(\.isCompleted).reduce(0) { $0 + $1.xpReward }
    }

    init() {
        let defaultUser = UserProfile(
            name: "You",
            avatarEmoji: "🔥",
            goals: [.fitness, .mind, .focus],
            routineLevel: "Inconsistent",
            wakeTime: "07:00",
            sleepTime: "23:00",
            difficulty: .normal,
            blockedApps: ["Instagram", "TikTok"]
        )
        self.program = ProgramGenerator.generate(for: defaultUser)
    }

    func toggleTask(_ taskId: UUID) {
        guard let idx = currentDay.tasks.firstIndex(where: { $0.id == taskId }) else { return }
        var day = currentDay
        let wasDone = day.tasks[idx].isCompleted
        day.tasks[idx].isCompleted.toggle()
        day.tasks[idx].isSkipped = false
        let delta = day.tasks[idx].xpReward

        if !wasDone {
            totalXP += delta
            if day.tasks.filter(\.isCompleted).count == 1 {
                streak += 1
                bestStreak = max(bestStreak, streak)
            }
            LRHaptics.success()
            showToast(delta)
        } else {
            totalXP = max(0, totalXP - delta)
        }
        currentDay = day
    }

    func skipTask(_ taskId: UUID) {
        guard let idx = currentDay.tasks.firstIndex(where: { $0.id == taskId }) else { return }
        var day = currentDay
        day.tasks[idx].isSkipped = true
        day.tasks[idx].isCompleted = false
        if program.user.difficulty == .hard {
            penaltyCount += 1
            totalXP = max(0, totalXP - 15)
            streak = 0
            LRHaptics.warning()
        } else {
            LRHaptics.impact(.light)
        }
        currentDay = day
    }

    func addQuickTask(title: String, category: GoalCategory = .focus, tier: TaskTier = .normal) {
        let trimmed = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        for dayIdx in currentDayIndex..<program.days.count {
            program.days[dayIdx].tasks.append(TaskItem(
                id: UUID(),
                title: trimmed,
                category: category,
                icon: category.icon,
                durationMinutes: 15,
                tier: tier,
                isKeystone: false
            ))
        }
    }

    func removeRecurringTask(title: String) {
        for dayIdx in currentDayIndex..<program.days.count {
            program.days[dayIdx].tasks.removeAll { $0.title == title }
        }
        LRHaptics.impact(.light)
    }

    func addXP(_ amount: Int) {
        totalXP += amount
        LRHaptics.success()
        showToast(amount)
    }

    func setMood(forDay dayId: Int, emoji: String) {
        guard let idx = program.days.firstIndex(where: { $0.id == dayId }) else { return }
        program.days[idx].moodEmoji = emoji
        LRHaptics.impact(.light)
    }

    func setJournal(forDay dayId: Int, text: String) {
        guard let idx = program.days.firstIndex(where: { $0.id == dayId }) else { return }
        program.days[idx].journalText = text
    }

    private func showToast(_ xp: Int) {
        withAnimation(.spring(response: 0.35, dampingFraction: 0.7)) {
            lastXPToast = xp
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.4) { [weak self] in
            withAnimation(.easeOut(duration: 0.2)) {
                self?.lastXPToast = nil
            }
        }
    }
}
