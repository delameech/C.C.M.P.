import Foundation

struct Conversation: Identifiable, Codable, Equatable, Hashable {
    let id: UUID
    let introId: UUID
    var isOpen: Bool
    let createdAt: Date
    
    enum CodingKeys: String, CodingKey {
        case id
        case introId = "intro_id"
        case isOpen = "is_open"
        case createdAt = "created_at"
    }
}

struct Message: Identifiable, Codable, Equatable, Hashable {
    let id: UUID
    let conversationId: UUID
    let senderId: UUID?  // nil for system messages
    var body: String
    var mediaUrls: [String]
    let createdAt: Date
    
    enum CodingKeys: String, CodingKey {
        case id
        case conversationId = "conversation_id"
        case senderId = "sender_id"
        case body
        case mediaUrls = "media_urls"
        case createdAt = "created_at"
    }
    
    var isSystemMessage: Bool { senderId == nil }
}

struct MessageDraft: Codable {
    var body: String
    var mediaUrls: [String]
    
    enum CodingKeys: String, CodingKey {
        case body
        case mediaUrls = "media_urls"
    }
}
