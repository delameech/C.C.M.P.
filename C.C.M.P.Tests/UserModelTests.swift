import XCTest
@testable import C_C_M_P

final class UserModelTests: XCTestCase {
    
    func testBuyerCanRequestIntrosWhenVerified() {
        // Given
        let user = AppUser(
            id: UUID(),
            email: "buyer@test.com",
            phone: nil,
            displayHandle: "TestBuyer",
            role: .buyer,
            region: "CO - Rockies",
            createdAt: Date(),
            verified: true,
            verificationStatus: .verified,
            bio: nil
        )
        
        // Then
        XCTAssertTrue(user.canRequestIntros)
    }
    
    func testBuyerCannotRequestIntrosWhenUnverified() {
        // Given
        let user = AppUser(
            id: UUID(),
            email: "buyer@test.com",
            phone: nil,
            displayHandle: "TestBuyer",
            role: .buyer,
            region: "CO - Rockies",
            createdAt: Date(),
            verified: false,
            verificationStatus: .unverified,
            bio: nil
        )
        
        // Then
        XCTAssertFalse(user.canRequestIntros)
    }
    
    func testGrowerCannotRequestIntros() {
        // Given
        let user = AppUser(
            id: UUID(),
            email: "grower@test.com",
            phone: nil,
            displayHandle: "TestGrower",
            role: .grower,
            region: "CO - Rockies",
            createdAt: Date(),
            verified: true,
            verificationStatus: .verified,
            bio: nil
        )
        
        // Then
        XCTAssertFalse(user.canRequestIntros)
    }
    
    func testRepCanModerate() {
        // Given
        let user = AppUser(
            id: UUID(),
            email: "rep@test.com",
            phone: nil,
            displayHandle: "TestRep",
            role: .rep,
            region: "CO - Rockies",
            createdAt: Date(),
            verified: true,
            verificationStatus: .verified,
            bio: nil
        )
        
        // Then
        XCTAssertTrue(user.canModerate)
    }
    
    func testReviewTeamCanModerate() {
        // Given
        let user = AppUser(
            id: UUID(),
            email: "review@test.com",
            phone: nil,
            displayHandle: "ReviewTeam",
            role: .review,
            region: nil,
            createdAt: Date(),
            verified: true,
            verificationStatus: .verified,
            bio: nil
        )
        
        // Then
        XCTAssertTrue(user.canModerate)
    }
    
    func testBuyerCannotModerate() {
        // Given
        let user = AppUser(
            id: UUID(),
            email: "buyer@test.com",
            phone: nil,
            displayHandle: "TestBuyer",
            role: .buyer,
            region: "CO - Rockies",
            createdAt: Date(),
            verified: true,
            verificationStatus: .verified,
            bio: nil
        )
        
        // Then
        XCTAssertFalse(user.canModerate)
    }
}
