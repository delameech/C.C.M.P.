import Foundation
import Combine

protocol AuthService {
    var currentUser: AppUser? { get }
    var isAuthenticated: Bool { get }
    var authStatePublisher: AnyPublisher<AppUser?, Never> { get }
    
    func signIn(email: String) async throws
    func verifyOTP(email: String, otp: String) async throws -> AppUser
    func signOut() async throws
    func refreshSession() async throws
    func updateProfile(_ updates: [String: Any]) async throws -> AppUser
}

final class SupabaseAuthService: AuthService, ObservableObject {
    @Published private(set) var currentUser: AppUser?
    
    var isAuthenticated: Bool { currentUser != nil }
    
    var authStatePublisher: AnyPublisher<AppUser?, Never> {
        $currentUser.eraseToAnyPublisher()
    }
    
    init() {
        // Initialize Supabase client
        // In production, use: import Supabase
        // let client = SupabaseClient(supabaseURL: Config.supabaseURL, supabaseKey: Config.supabaseAnonKey)
        
        // Check for existing session
        Task {
            await loadSession()
        }
    }
    
    func signIn(email: String) async throws {
        // TODO: Implement Supabase Auth OTP
        // await supabase.auth.signInWithOtp(email: email)
        print("📧 Sending OTP to \(email)")
    }
    
    func verifyOTP(email: String, otp: String) async throws -> AppUser {
        // TODO: Implement Supabase Auth verification
        // let session = try await supabase.auth.verifyOtp(email: email, token: otp)
        // let userId = session.user.id
        
        // Fetch user profile from app_user table
        // let user = try await fetchUserProfile(userId)
        
        // Mock for now
        let user = AppUser(
            id: UUID(),
            email: email,
            phone: nil,
            displayHandle: "TestUser",
            role: .buyer,
            region: "CO - Front Range",
            createdAt: Date(),
            verified: false,
            verificationStatus: .unverified,
            bio: nil
        )
        
        await MainActor.run {
            self.currentUser = user
        }
        
        return user
    }
    
    func signOut() async throws {
        // TODO: Implement Supabase sign out
        // try await supabase.auth.signOut()
        
        await MainActor.run {
            self.currentUser = nil
        }
    }
    
    func refreshSession() async throws {
        // TODO: Implement session refresh
        // try await supabase.auth.refreshSession()
    }
    
    func updateProfile(_ updates: [String: Any]) async throws -> AppUser {
        guard currentUser?.id != nil else {
            throw NSError(domain: "AuthService", code: 401, userInfo: [NSLocalizedDescriptionKey: "Not authenticated"])
        }
        
        // TODO: Update app_user table
        // let updated = try await supabase
        //     .from("app_user")
        //     .update(updates)
        //     .eq("id", userId)
        //     .single()
        //     .execute()
        
        // For now, mock update
        guard let user = currentUser else { throw NSError(domain: "AuthService", code: 500) }
        
        await MainActor.run {
            self.currentUser = user
        }
        
        return user
    }
    
    private func loadSession() async {
        // TODO: Load existing Supabase session
        // if let session = supabase.auth.session {
        //     let user = try? await fetchUserProfile(session.user.id)
        //     await MainActor.run { self.currentUser = user }
        // }
    }
    
    private func fetchUserProfile(_ userId: UUID) async throws -> AppUser {
        // TODO: Fetch from Supabase
        // let user = try await supabase
        //     .from("app_user")
        //     .select()
        //     .eq("id", userId)
        //     .single()
        //     .execute()
        // return user
        throw NSError(domain: "AuthService", code: 501, userInfo: [NSLocalizedDescriptionKey: "Not implemented"])
    }
}
