import Foundation

struct GrowerProfile: Identifiable, Codable, Equatable {
    var id: UUID { userId }
    let userId: UUID
    var farmName: String?
    var story: String?
    var growingMethods: [String]
    var elevationM: Int?
    var photoUrls: [String]
    var isApproved: Bool
    var approvedBy: UUID?
    var approvedAt: Date?
    
    enum CodingKeys: String, CodingKey {
        case userId = "user_id"
        case farmName = "farm_name"
        case story
        case growingMethods = "growing_methods"
        case elevationM = "elevation_m"
        case photoUrls = "photo_urls"
        case isApproved = "is_approved"
        case approvedBy = "approved_by"
        case approvedAt = "approved_at"
    }
    
    var elevationDisplay: String? {
        guard let elevation = elevationM else { return nil }
        let feet = Int(Double(elevation) * 3.28084)
        return "\(feet) ft (\(elevation) m)"
    }
    
    var methodsDisplay: String {
        growingMethods.map { $0.replacingOccurrences(of: "-", with: " ").capitalized }.joined(separator: ", ")
    }
}

struct GrowerProfileDraft: Codable {
    var farmName: String
    var story: String
    var growingMethods: [String]
    var elevationM: Int?
    var photoUrls: [String]
    
    enum CodingKeys: String, CodingKey {
        case farmName = "farm_name"
        case story
        case growingMethods = "growing_methods"
        case elevationM = "elevation_m"
        case photoUrls = "photo_urls"
    }
}
