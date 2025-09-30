import Foundation
import SwiftUI
import Combine

@MainActor
final class ModerationStore: ObservableObject {
    @Published var pendingLots: [Lot] = []
    @Published var pendingFlags: [Flag] = []
    @Published var pendingVerifications: [VerificationApplication] = []
    @Published var auditLogs: [AuditLog] = []
    @Published var isLoading = false
    @Published var error: String?
    
    private let moderationService: ModerationService
    private let verificationService: VerificationService
    
    init(moderationService: ModerationService, verificationService: VerificationService) {
        self.moderationService = moderationService
        self.verificationService = verificationService
    }
    
    func loadPendingLots() async {
        isLoading = true
        error = nil
        defer { isLoading = false }
        
        do {
            pendingLots = try await moderationService.fetchPendingLots()
        } catch {
            self.error = error.localizedDescription
        }
    }
    
    func reviewLot(id: UUID, action: String, notes: String?) async -> Bool {
        isLoading = true
        error = nil
        defer { isLoading = false }
        
        do {
            try await moderationService.reviewLot(id: id, action: action, notes: notes)
            pendingLots.removeAll { $0.id == id }
            return true
        } catch {
            self.error = error.localizedDescription
            return false
        }
    }
    
    func loadPendingFlags() async {
        isLoading = true
        error = nil
        defer { isLoading = false }
        
        do {
            pendingFlags = try await moderationService.fetchPendingFlags()
        } catch {
            self.error = error.localizedDescription
        }
    }
    
    func resolveFlag(id: UUID, action: String, notes: String?) async -> Bool {
        isLoading = true
        error = nil
        defer { isLoading = false }
        
        do {
            try await moderationService.resolveFlag(id: id, action: action, notes: notes)
            pendingFlags.removeAll { $0.id == id }
            return true
        } catch {
            self.error = error.localizedDescription
            return false
        }
    }
    
    func loadPendingVerifications() async {
        isLoading = true
        error = nil
        defer { isLoading = false }
        
        do {
            pendingVerifications = try await verificationService.fetchPendingApplications()
        } catch {
            self.error = error.localizedDescription
        }
    }
    
    func reviewVerification(id: UUID, action: String, notes: String?) async -> Bool {
        isLoading = true
        error = nil
        defer { isLoading = false }
        
        do {
            try await verificationService.reviewApplication(id: id, action: action, notes: notes)
            pendingVerifications.removeAll { $0.id == id }
            return true
        } catch {
            self.error = error.localizedDescription
            return false
        }
    }
    
    func loadAuditLogs() async {
        isLoading = true
        error = nil
        defer { isLoading = false }
        
        do {
            auditLogs = try await moderationService.fetchAuditLogs(limit: 100)
        } catch {
            self.error = error.localizedDescription
        }
    }
    
    func submitFlag(_ draft: FlagDraft) async -> Bool {
        isLoading = true
        error = nil
        defer { isLoading = false }
        
        do {
            _ = try await moderationService.submitFlag(draft)
            return true
        } catch {
            self.error = error.localizedDescription
            return false
        }
    }
}
