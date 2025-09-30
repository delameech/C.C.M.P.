import Foundation

struct PrivateFeedback: Identifiable, Codable, Equatable {
    let id: UUID
    let fromUser: UUID
    let toUser: UUID
    let introId: UUID?
    var rating: Int  // 1-5
    var notes: String?
    let createdAt: Date
    
    enum CodingKeys: String, CodingKey {
        case id
        case fromUser = "from_user"
        case toUser = "to_user"
        case introId = "intro_id"
        case rating
        case notes
        case createdAt = "created_at"
    }
}

struct FeedbackDraft: Codable {
    var toUser: UUID
    var introId: UUID?
    var rating: Int
    var notes: String
    
    enum CodingKeys: String, CodingKey {
        case toUser = "to_user"
        case introId = "intro_id"
        case rating
        case notes
    }
}
