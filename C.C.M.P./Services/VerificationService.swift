import Foundation

protocol VerificationService {
    func submitApplication(_ draft: VerificationDraft) async throws -> VerificationApplication
    func fetchMyApplication() async throws -> VerificationApplication?
    func fetchPendingApplications() async throws -> [VerificationApplication]  // For review team
    func reviewApplication(id: UUID, action: String, notes: String?) async throws
}

final class SupabaseVerificationService: VerificationService {
    private let authService: AuthService
    
    init(authService: AuthService) {
        self.authService = authService
    }
    
    func submitApplication(_ draft: VerificationDraft) async throws -> VerificationApplication {
        guard authService.currentUser?.id != nil else {
            throw NSError(domain: "VerificationService", code: 401)
        }
        
        // TODO: Insert application
        // let application = try await supabase
        //     .from("verification_application")
        //     .insert([
        //         "user_id": userId,
        //         "role_applied": draft.roleApplied.rawValue,
        //         "references_text": draft.referencesText,
        //         "status": "pending"
        //     ])
        //     .single()
        //     .execute()
        
        throw NSError(domain: "VerificationService", code: 501)
    }
    
    func fetchMyApplication() async throws -> VerificationApplication? {
        guard authService.currentUser?.id != nil else {
            throw NSError(domain: "VerificationService", code: 401)
        }
        
        // TODO: Fetch user's most recent application
        // let application = try? await supabase
        //     .from("verification_application")
        //     .select()
        //     .eq("user_id", userId)
        //     .order("created_at", ascending: false)
        //     .limit(1)
        //     .maybeSingle()
        //     .execute()
        
        return nil
    }
    
    func fetchPendingApplications() async throws -> [VerificationApplication] {
        guard authService.currentUser?.canModerate == true else {
            throw NSError(domain: "VerificationService", code: 403)
        }
        
        // TODO: Fetch pending applications
        // let applications = try await supabase
        //     .from("verification_application")
        //     .select()
        //     .eq("status", "pending")
        //     .order("created_at", ascending: true)
        //     .execute()
        
        return []
    }
    
    func reviewApplication(id: UUID, action: String, notes: String?) async throws {
        guard let reviewerId = authService.currentUser?.id,
              authService.currentUser?.canModerate == true else {
            throw NSError(domain: "VerificationService", code: 403)
        }
        
        _ = reviewerId  // Will be used in actual Supabase implementation
        
        // TODO: Call edge function
        // try await supabase.functions.invoke("on-verification-submit", body: [
        //     "applicationId": id,
        //     "action": action,
        //     "reviewerId": reviewerId,
        //     "notes": notes
        // ])
    }
}
