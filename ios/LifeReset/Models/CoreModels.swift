import Foundation

enum Difficulty: String, Codable, CaseIterable, Identifiable {
    case fun, normal, hard
    var id: String { rawValue }

    var title: String {
        switch self {
        case .fun:    return "Fun"
        case .normal: return "Normal"
        case .hard:   return "Hard Mode"
        }
    }

    var subtitle: String {
        switch self {
        case .fun:    return "Gentle ramp, zero penalties"
        case .normal: return "Balanced 66-day challenge"
        case .hard:   return "Missed days cost XP & streak"
        }
    }
}

enum GoalCategory: String, Codable, CaseIterable, Identifiable {
    case fitness, mind, focus, sleep, money, learning, social, quitVice
    var id: String { rawValue }

    var title: String {
        switch self {
        case .fitness:  return "Fitness"
        case .mind:     return "Mind"
        case .focus:    return "Focus"
        case .sleep:    return "Sleep"
        case .money:    return "Money"
        case .learning: return "Learning"
        case .social:   return "Social"
        case .quitVice: return "Quit Vice"
        }
    }

    var icon: String {
        switch self {
        case .fitness:  return "figure.run"
        case .mind:     return "brain.head.profile"
        case .focus:    return "scope"
        case .sleep:    return "moon.stars.fill"
        case .money:    return "dollarsign.circle.fill"
        case .learning: return "book.fill"
        case .social:   return "person.2.fill"
        case .quitVice: return "nosign"
        }
    }
}

enum TaskTier: String, Codable {
    case trivial, easy, normal, hard, elite

    var baseXP: Int {
        switch self {
        case .trivial: return 5
        case .easy:    return 10
        case .normal:  return 20
        case .hard:    return 35
        case .elite:   return 50
        }
    }
}

struct UserProfile: Codable, Hashable {
    var name: String
    var avatarEmoji: String
    var goals: [GoalCategory]
    var routineLevel: String
    var wakeTime: String
    var sleepTime: String
    var difficulty: Difficulty
    var blockedApps: [String]
}

struct TaskItem: Identifiable, Codable, Hashable {
    let id: UUID
    var title: String
    var category: GoalCategory
    var icon: String
    var durationMinutes: Int
    var tier: TaskTier
    var isKeystone: Bool
    var isCompleted: Bool = false
    var isSkipped: Bool = false

    var xpReward: Int {
        tier.baseXP * (isKeystone ? 2 : 1)
    }
}

struct ProgramDay: Identifiable, Codable, Hashable {
    let id: Int // 1...66
    var date: Date
    var isRestDay: Bool
    var isMilestone: Bool
    var tasks: [TaskItem]
    var moodEmoji: String?
    var journalText: String = ""
}

struct Program: Codable {
    let id: UUID
    let createdAt: Date
    var user: UserProfile
    var days: [ProgramDay]
}
