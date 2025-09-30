import Foundation

enum FlagTargetType: String, Codable {
    case user
    case lot
    case message
    
    var displayName: String {
        rawValue.capitalized
    }
}

struct Flag: Identifiable, Codable, Equatable {
    let id: UUID
    let reporterId: UUID
    var targetType: FlagTargetType
    var targetId: UUID
    var reason: String
    let createdAt: Date
    var resolved: Bool
    var resolverId: UUID?
    var resolvedAt: Date?
    
    enum CodingKeys: String, CodingKey {
        case id
        case reporterId = "reporter_id"
        case targetType = "target_type"
        case targetId = "target_id"
        case reason
        case createdAt = "created_at"
        case resolved
        case resolverId = "resolver_id"
        case resolvedAt = "resolved_at"
    }
    
    var isPending: Bool { !resolved }
}

struct FlagDraft: Codable {
    var targetType: FlagTargetType
    var targetId: UUID
    var reason: String
    
    enum CodingKeys: String, CodingKey {
        case targetType = "target_type"
        case targetId = "target_id"
        case reason
    }
}
