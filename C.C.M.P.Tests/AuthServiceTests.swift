import XCTest
@testable import C_C_M_P

final class AuthServiceTests: XCTestCase {
    var authService: SupabaseAuthService!
    
    override func setUp() {
        super.setUp()
        authService = SupabaseAuthService()
    }
    
    override func tearDown() {
        authService = nil
        super.tearDown()
    }
    
    func testSignInSendsOTP() async throws {
        // Given
        let email = "test@example.com"
        
        // When
        try await authService.signIn(email: email)
        
        // Then
        // In a real test, verify OTP was sent via mock service
        // For now, just verify no exception thrown
    }
    
    func testSignOutClearsCurrentUser() async throws {
        // Given
        let email = "test@example.com"
        let otp = "123456"
        _ = try await authService.verifyOTP(email: email, otp: otp)
        XCTAssertNotNil(authService.currentUser)
        
        // When
        try await authService.signOut()
        
        // Then
        XCTAssertNil(authService.currentUser)
    }
    
    func testIsAuthenticatedReturnsTrueWhenUserExists() async throws {
        // Given
        let email = "test@example.com"
        let otp = "123456"
        
        // When
        _ = try await authService.verifyOTP(email: email, otp: otp)
        
        // Then
        XCTAssertTrue(authService.isAuthenticated)
    }
    
    func testIsAuthenticatedReturnsFalseWhenNoUser() {
        // Then
        XCTAssertFalse(authService.isAuthenticated)
    }
}
