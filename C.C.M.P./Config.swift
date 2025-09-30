import Foundation

/// Configuration for T.C.M.P. app
/// In production, load from environment variables or secure config
struct Config {
    // MARK: - Supabase
    static let supabaseURL = URL(string: "YOUR_SUPABASE_URL")!
    static let supabaseAnonKey = "YOUR_SUPABASE_ANON_KEY"
    
    // MARK: - App
    static let appVersion = "1.0.0"
    static let minIOSVersion = "17.0"
    
    // MARK: - Feature Flags
    static let enableMapView = true
    static let enablePushNotifications = true
    static let enableEscrow = false // Post-MVP
    
    // MARK: - Limits
    static let maxPhotosPerLot = 8
    static let maxPhotosPerGrowerProfile = 12
    static let messageCharacterLimit = 2000
    static let bioCharacterLimit = 500
    
    // MARK: - Regions
    static let availableRegions = [
        "CO - Rockies",
        "CO - Front Range",
        "CO - Western Slope"
    ]
    
    // MARK: - Growing Methods
    static let growingMethods = [
        "organic",
        "dry-farmed",
        "heirloom-focused",
        "high-altitude",
        "greenhouse",
        "hydroponic",
        "urban",
        "heritage-seeds",
        "seed-saving",
        "small-batch"
    ]
}
