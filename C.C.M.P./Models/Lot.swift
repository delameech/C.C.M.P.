import Foundation

enum LotStatus: String, Codable, CaseIterable, Hashable {
    case draft
    case pendingReview = "pending_review"
    case approved
    case rejected
    case archived
    
    var displayName: String {
        switch self {
        case .draft: return "Draft"
        case .pendingReview: return "Pending Review"
        case .approved: return "Approved"
        case .rejected: return "Rejected"
        case .archived: return "Archived"
        }
    }
    
    var chipColor: String {
        switch self {
        case .draft: return "gray"
        case .pendingReview: return "orange"
        case .approved: return "green"
        case .rejected: return "red"
        case .archived: return "gray"
        }
    }
}

struct Lot: Identifiable, Codable, Equatable, Hashable {
    let id: UUID
    let growerId: UUID
    var title: String
    var variety: String
    var quantityBand: String?
    var harvestWindow: DateRange?
    var tastingNotes: String?
    var priceVisibility: String
    var region: String?
    var photos: [String]
    var status: LotStatus
    var createdAt: Date
    var updatedAt: Date
    
    enum CodingKeys: String, CodingKey {
        case id
        case growerId = "grower_id"
        case title
        case variety
        case quantityBand = "quantity_band"
        case harvestWindow = "harvest_window"
        case tastingNotes = "tasting_notes"
        case priceVisibility = "price_visibility"
        case region
        case photos
        case status
        case createdAt = "created_at"
        case updatedAt = "updated_at"
    }
    
    var harvestWindowDisplay: String {
        guard let window = harvestWindow else { return "Season TBD" }
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        return "\(formatter.string(from: window.start)) – \(formatter.string(from: window.end))"
    }
    
    var isActive: Bool {
        status == .approved
    }
}

struct DateRange: Codable, Equatable, Hashable {
    let start: Date
    let end: Date
    
    init(start: Date, end: Date) {
        self.start = start
        self.end = end
    }
    
    // Custom Codable for PostgreSQL daterange format
    init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        let dateString = try container.decode(String.self)
        
        // Parse PostgreSQL daterange: "[2025-09-01,2025-09-30)"
        let cleaned = dateString
            .replacingOccurrences(of: "[", with: "")
            .replacingOccurrences(of: ")", with: "")
        let dates = cleaned.split(separator: ",").map(String.init)
        
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        
        guard dates.count == 2,
              let startDate = formatter.date(from: dates[0]),
              let endDate = formatter.date(from: dates[1]) else {
            throw DecodingError.dataCorruptedError(in: container, debugDescription: "Invalid date range format")
        }
        
        self.start = startDate
        self.end = endDate
    }
    
    func encode(to encoder: Encoder) throws {
        var container = encoder.singleValueContainer()
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        let rangeString = "[\(formatter.string(from: start)),\(formatter.string(from: end)))"
        try container.encode(rangeString)
    }
}

struct LotDraft: Codable {
    var title: String
    var variety: String
    var quantityBand: String
    var harvestWindow: DateRange?
    var tastingNotes: String
    var region: String
    var photos: [String]
    
    enum CodingKeys: String, CodingKey {
        case title
        case variety
        case quantityBand = "quantity_band"
        case harvestWindow = "harvest_window"
        case tastingNotes = "tasting_notes"
        case region
        case photos
    }
}

struct LotFilters: Codable, Equatable {
    var region: String?
    var variety: String?
    var growingMethods: [String]
    var harvestStart: Date?
    var harvestEnd: Date?
    
    static let `default` = LotFilters(
        region: nil,
        variety: nil,
        growingMethods: [],
        harvestStart: nil,
        harvestEnd: nil
    )
    
    var isActive: Bool {
        region != nil || variety != nil || !growingMethods.isEmpty || harvestStart != nil || harvestEnd != nil
    }
}
