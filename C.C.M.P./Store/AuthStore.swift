import Foundation
import SwiftUI
import Combine

@MainActor
final class AuthStore: ObservableObject {
    @Published var currentUser: AppUser?
    @Published var isLoading = false
    @Published var error: String?
    @Published var verificationApp: VerificationApplication?
    
    private let authService: AuthService
    private let verificationService: VerificationService
    private var cancellables = Set<AnyCancellable>()
    
    var isAuthenticated: Bool { currentUser != nil }
    var needsVerification: Bool {
        guard let user = currentUser else { return false }
        return !user.verified && user.verificationStatus == .unverified
    }
    
    init(authService: AuthService, verificationService: VerificationService) {
        self.authService = authService
        self.verificationService = verificationService
        
        // Subscribe to auth state changes
        authService.authStatePublisher
            .receive(on: DispatchQueue.main)
            .sink { [weak self] user in
                self?.currentUser = user
                if user != nil {
                    Task { await self?.loadVerificationStatus() }
                }
            }
            .store(in: &cancellables)
    }
    
    func sendOTP(email: String) async {
        isLoading = true
        error = nil
        defer { isLoading = false }
        
        do {
            try await authService.signIn(email: email)
        } catch {
            self.error = error.localizedDescription
        }
    }
    
    func verifyOTP(email: String, otp: String) async -> Bool {
        isLoading = true
        error = nil
        defer { isLoading = false }
        
        do {
            let user = try await authService.verifyOTP(email: email, otp: otp)
            currentUser = user
            return true
        } catch {
            self.error = error.localizedDescription
            return false
        }
    }
    
    func signOut() async {
        isLoading = true
        defer { isLoading = false }
        
        do {
            try await authService.signOut()
            currentUser = nil
            verificationApp = nil
        } catch {
            self.error = error.localizedDescription
        }
    }
    
    func submitVerification(_ draft: VerificationDraft) async -> Bool {
        isLoading = true
        error = nil
        defer { isLoading = false }
        
        do {
            let app = try await verificationService.submitApplication(draft)
            verificationApp = app
            return true
        } catch {
            self.error = error.localizedDescription
            return false
        }
    }
    
    func updateProfile(displayHandle: String?, bio: String?) async -> Bool {
        isLoading = true
        error = nil
        defer { isLoading = false }
        
        var updates: [String: Any] = [:]
        if let handle = displayHandle { updates["display_handle"] = handle }
        if let bio = bio { updates["bio"] = bio }
        
        do {
            let updated = try await authService.updateProfile(updates)
            currentUser = updated
            return true
        } catch {
            self.error = error.localizedDescription
            return false
        }
    }
    
    private func loadVerificationStatus() async {
        do {
            verificationApp = try await verificationService.fetchMyApplication()
        } catch {
            // Silently fail - user may not have applied yet
        }
    }
    
    // MARK: - Debug Only
    #if DEBUG
    func debugBypassAuth(role: UserRole = .buyer, verified: Bool = true) {
        let debugUser = AppUser(
            id: UUID(),
            email: "debug@tcmp.test",
            phone: nil,
            displayHandle: "DebugUser",
            role: role,
            region: "CO - Front Range",
            createdAt: Date(),
            verified: verified,
            verificationStatus: verified ? .verified : .pending,
            bio: "Debug user for testing"
        )
        
        currentUser = debugUser
    }
    #endif
}
