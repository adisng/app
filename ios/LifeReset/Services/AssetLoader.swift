import Foundation

enum AssetLoader {
    static func load<T: Decodable>(_ filename: String, as type: T.Type = T.self) -> T? {
        guard let url = Bundle.main.url(forResource: filename, withExtension: "json") else {
            return nil
        }
        do {
            let data = try Data(contentsOf: url)
            return try JSONDecoder().decode(T.self, from: data)
        } catch {
            print("Failed to decode \(filename).json: \(error)")
            return nil
        }
    }

    static func loadCourses() -> [Course] {
        let academy = load("academy_courses", as: [Course].self) ?? []
        let habits = load("habit_courses", as: [Course].self) ?? []
        return academy + habits
    }

    static func loadBooks() -> [LearningBook] {
        load("learning_books", as: [LearningBook].self) ?? []
    }

    static func loadMotivationalCards() -> [MotivationalCard] {
        load("all_motivational_cards", as: [MotivationalCard].self) ?? []
    }

    static func loadInsightTips() -> [InsightTip] {
        load("insight_tips", as: InsightTipsEnvelope.self)?.tips ?? []
    }
}
