import Foundation

struct PartnerProfile: Identifiable, Codable, Hashable {
    let id: String
    var name: String
    var xp: Int
    var streak: Int
    var todayScore: Int

    var level: Int {
        max(1, (xp / 100) + 1)
    }

    var levelProgress: Double {
        Double(xp % 100) / 100.0
    }
}

struct ChatMessage: Identifiable, Codable, Hashable {
    let id: UUID
    let senderId: String
    let senderName: String
    let text: String
    let timestamp: Date
}
