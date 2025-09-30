import Foundation

struct VerificationApplication: Identifiable, Codable, Equatable {
    let id: UUID
    let userId: UUID
    var roleApplied: UserRole
    var referencesText: String?
    var status: String  // pending|approved|declined
    var reviewerId: UUID?
    var reviewedAt: Date?
    let createdAt: Date
    
    enum CodingKeys: String, CodingKey {
        case id
        case userId = "user_id"
        case roleApplied = "role_applied"
        case referencesText = "references_text"
        case status
        case reviewerId = "reviewer_id"
        case reviewedAt = "reviewed_at"
        case createdAt = "created_at"
    }
    
    var isPending: Bool { status == "pending" }
    var isApproved: Bool { status == "approved" }
    var isDeclined: Bool { status == "declined" }
}

struct VerificationDraft: Codable {
    var roleApplied: UserRole
    var referencesText: String
    
    enum CodingKeys: String, CodingKey {
        case roleApplied = "role_applied"
        case referencesText = "references_text"
    }
}
