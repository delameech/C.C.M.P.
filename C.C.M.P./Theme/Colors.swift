import SwiftUI

#if canImport(UIKit)
import UIKit
#endif

extension Color {
    // MARK: - Brand Colors
    static let tomatoRed = Color(red: 0.9, green: 0.2, blue: 0.15)
    static let tomatoRedDark = Color(red: 0.7, green: 0.15, blue: 0.1)
    static let leafGreen = Color(red: 0.2, green: 0.6, blue: 0.3)
    static let earthBrown = Color(red: 0.4, green: 0.3, blue: 0.2)
    static let mountainBlue = Color(red: 0.3, green: 0.5, blue: 0.7)
    
    // MARK: - Semantic Colors
    static let primaryAccent = tomatoRed
    static let secondaryAccent = leafGreen
    
    // MARK: - Status Colors
    static let statusApproved = Color.green
    static let statusPending = Color.orange
    static let statusRejected = Color.red
    static let statusDraft = Color.gray
    
    // MARK: - UI Elements
    #if canImport(UIKit)
    static let cardBackground = Color(uiColor: .systemBackground)
    static let cardBackgroundSecondary = Color(uiColor: .secondarySystemBackground)
    static let divider = Color(uiColor: .separator)
    
    // MARK: - Text
    static let textPrimary = Color(uiColor: .label)
    static let textSecondary = Color(uiColor: .secondaryLabel)
    static let textTertiary = Color(uiColor: .tertiaryLabel)
    #else
    // macOS fallbacks
    static let cardBackground = Color(white: 1.0)
    static let cardBackgroundSecondary = Color(white: 0.95)
    static let divider = Color(white: 0.8)
    
    // MARK: - Text
    static let textPrimary = Color.primary
    static let textSecondary = Color.secondary
    static let textTertiary = Color.gray
    #endif
}
