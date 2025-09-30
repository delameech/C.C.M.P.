import Foundation

enum UserRole: String, Codable, CaseIterable {
    case buyer
    case grower
    case rep
    case review
    case admin
    
    var displayName: String {
        switch self {
        case .buyer: return "Buyer"
        case .grower: return "Grower"
        case .rep: return "Regional Rep"
        case .review: return "Review Team"
        case .admin: return "Admin"
        }
    }
}

enum VerificationStatus: String, Codable {
    case unverified
    case pending
    case verified
    case declined
    
    var displayName: String {
        switch self {
        case .unverified: return "Not Verified"
        case .pending: return "Pending Review"
        case .verified: return "Verified"
        case .declined: return "Declined"
        }
    }
}

struct AppUser: Identifiable, Codable, Equatable {
    let id: UUID
    var email: String?
    var phone: String?
    var displayHandle: String?
    var role: UserRole
    var region: String?
    var createdAt: Date
    var verified: Bool
    var verificationStatus: VerificationStatus
    var bio: String?
    
    enum CodingKeys: String, CodingKey {
        case id
        case email
        case phone
        case displayHandle = "display_handle"
        case role
        case region
        case createdAt = "created_at"
        case verified
        case verificationStatus = "verification_status"
        case bio
    }
    
    var isVerified: Bool { verified }
    var canRequestIntros: Bool { verified && role == .buyer }
    var canModerate: Bool { role == .rep || role == .review || role == .admin }
}
