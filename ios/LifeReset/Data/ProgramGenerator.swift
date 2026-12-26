import Foundation

enum ProgramGenerator {
    static let milestoneDays: Set<Int> = [7, 14, 30, 60, 90]

    private static let taskPool: [GoalCategory: [String]] = [
        .fitness:  ["10-min walk", "20 push-ups", "Full-body stretch", "30-min workout"],
        .mind:     ["5-min breathing", "Write 3 gratitudes", "10-min meditation", "Digital sunset"],
        .focus:    ["25-min deep work", "No phone first 30m", "Plan top 3 tasks", "Single-task block"],
        .sleep:    ["Lights out on time", "No caffeine after 2pm", "Evening wind-down", "8h sleep target"],
        .money:    ["Log daily spend", "No impulse buy", "Review budget", "Save spare change"],
        .learning: ["Read 10 pages", "1 Academy lesson", "Learn 1 new concept", "Review notes"],
        .social:   ["Check in on partner", "Send a kind message", "Quality time (no phone)", "Share today's win"],
        .quitVice: ["Urge surf 5 min", "Avoid trigger app", "Replace habit once", "Evening clean check"]
    ]

    static func generate(for user: UserProfile, startDate: Date = Date()) -> Program {
        let activeGoals = user.goals.isEmpty ? [.fitness, .mind, .focus] : user.goals
        let baseCount: Int = {
            switch user.difficulty {
            case .fun:    return 2
            case .normal: return 3
            case .hard:   return 4
            }
        }()

        var days: [ProgramDay] = []
        let calendar = Calendar.current

        for dayNum in 1...90 {
            let date = calendar.date(byAdding: .day, value: dayNum - 1, to: startDate) ?? startDate
            let isRest = (dayNum % 7 == 0)
            let isMilestone = milestoneDays.contains(dayNum)

            let rampBonus = dayNum > 40 ? 1 : 0
            let taskCount = isRest ? 1 : min(5, baseCount + rampBonus)

            let tier: TaskTier = {
                if isRest { return .trivial }
                if dayNum <= 10 { return user.difficulty == .hard ? .easy : .trivial }
                if dayNum <= 25 { return user.difficulty == .hard ? .normal : .easy }
                if dayNum <= 45 { return user.difficulty == .hard ? .hard : .normal }
                return user.difficulty == .hard ? .elite : .hard
            }()

            var tasks: [TaskItem] = []
            for idx in 0..<taskCount {
                let goal = activeGoals[(dayNum + idx) % activeGoals.count]
                let options = taskPool[goal] ?? ["Daily habit"]
                let title = isRest ? "Active recovery & reflect" : options[(dayNum + idx) % options.count]
                let duration = isRest ? 10 : (tier == .trivial ? 5 : tier == .easy ? 10 : tier == .normal ? 20 : 30)

                tasks.append(TaskItem(
                    id: UUID(),
                    title: title,
                    category: goal,
                    icon: goal.icon,
                    durationMinutes: duration,
                    tier: tier,
                    isKeystone: idx == 0 && !isRest
                ))
            }

            days.append(ProgramDay(
                id: dayNum,
                date: date,
                isRestDay: isRest,
                isMilestone: isMilestone,
                tasks: tasks
            ))
        }

        return Program(id: UUID(), createdAt: Date(), user: user, days: days)
    }
}
