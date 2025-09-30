import Foundation

enum IntroStatus: String, Codable, CaseIterable {
    case requested
    case routed
    case accepted
    case declined
    case closed
    
    var displayName: String {
        switch self {
        case .requested: return "Requested"
        case .routed: return "In Progress"
        case .accepted: return "Accepted"
        case .declined: return "Declined"
        case .closed: return "Closed"
        }
    }
}

struct IntroRequest: Identifiable, Codable, Equatable {
    let id: UUID
    let buyerId: UUID
    let lotId: UUID
    var repId: UUID?
    var status: IntroStatus
    let createdAt: Date
    
    enum CodingKeys: String, CodingKey {
        case id
        case buyerId = "buyer_id"
        case lotId = "lot_id"
        case repId = "rep_id"
        case status
        case createdAt = "created_at"
    }
    
    var isActive: Bool {
        status != .closed && status != .declined
    }
}
