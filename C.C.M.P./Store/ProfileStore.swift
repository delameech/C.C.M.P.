import Foundation
import SwiftUI
import Combine

@MainActor
final class ProfileStore: ObservableObject {
    @Published var growerProfile: GrowerProfile?
    @Published var myLots: [Lot] = []
    @Published var isLoading = false
    @Published var error: String?
    
    private let listingsService: ListingsService
    private let authService: AuthService
    
    var isGrower: Bool {
        authService.currentUser?.role == .grower
    }
    
    init(listingsService: ListingsService, authService: AuthService) {
        self.listingsService = listingsService
        self.authService = authService
    }
    
    func loadProfile() async {
        guard let userId = authService.currentUser?.id else { return }
        
        isLoading = true
        error = nil
        defer { isLoading = false }
        
        do {
            growerProfile = try await listingsService.fetchGrowerProfile(userId: userId)
        } catch {
            // May not have profile yet
        }
    }
    
    func loadMyLots() async {
        guard let userId = authService.currentUser?.id else { return }
        
        isLoading = true
        error = nil
        defer { isLoading = false }
        
        do {
            myLots = try await listingsService.fetchGrowerLots(growerId: userId)
        } catch {
            self.error = error.localizedDescription
        }
    }
    
    func updateProfile(_ draft: GrowerProfileDraft) async -> Bool {
        isLoading = true
        error = nil
        defer { isLoading = false }
        
        do {
            growerProfile = try await listingsService.updateGrowerProfile(draft)
            return true
        } catch {
            self.error = error.localizedDescription
            return false
        }
    }
    
    func submitLot(_ draft: LotDraft) async -> Bool {
        isLoading = true
        error = nil
        defer { isLoading = false }
        
        do {
            let lot = try await listingsService.submitLot(draft)
            myLots.insert(lot, at: 0)
            return true
        } catch {
            self.error = error.localizedDescription
            return false
        }
    }
    
    func deleteLot(_ lot: Lot) async -> Bool {
        isLoading = true
        error = nil
        defer { isLoading = false }
        
        do {
            try await listingsService.deleteLot(id: lot.id)
            myLots.removeAll { $0.id == lot.id }
            return true
        } catch {
            self.error = error.localizedDescription
            return false
        }
    }
}
