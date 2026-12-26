import Foundation

struct Course: Identifiable, Codable, Hashable {
    let id: String
    let title: String
    let description: String
    let iconName: String?
    let estimatedMinutes: Int?
    let lessons: [Lesson]
}

struct Lesson: Identifiable, Codable, Hashable {
    let id: String
    let title: String
    let subtitle: String?
    let iconName: String?
    let estimatedMinutes: Int?
    let keyTakeaway: String?
    let source: String?
    let pull: String?
    let glyph: String?
    let toneHex: String?
    let accentHex: String?
    let words: Int?
    let content: String?
}

struct LearningBook: Identifiable, Codable, Hashable {
    let id: String
    let type: String?
    let title: String
    let author: String
    let authorBio: String?
    let year: Int?
    let rating: Double?
    let reviewer: String?
    let readTime: String?
    let category: String?
    let readReason: String?
    let learningOutcomes: [String]?
    let keyPoints: [String]?
}

struct MotivationalCard: Identifiable, Codable, Hashable {
    let id: String
    let rarity: String?
    let type: String?
    let content: String
    let source: String?
    let author: String?
}

struct InsightTipsEnvelope: Codable {
    let version: Int?
    let tips: [InsightTip]
}

struct InsightTip: Identifiable, Codable, Hashable {
    let id: String
    let category: String?
    let orderIndex: Int?
    let version: Int?
    let isPublished: Bool?
    let payload: InsightTipPayload?

    enum CodingKeys: String, CodingKey {
        case id, category, version, payload
        case orderIndex = "order_index"
        case isPublished = "is_published"
    }
}

struct InsightTipPayload: Codable, Hashable {
    let title: String?
    let body: String?
    let message: String?
}
