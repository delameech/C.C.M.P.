import Foundation
import SwiftUI
import Combine

@MainActor
final class DiscoverStore: ObservableObject {
    @Published var lots: [Lot] = []
    @Published var filters: LotFilters = .default
    @Published var isLoading = false
    @Published var error: String?
    @Published var selectedLot: Lot?
    
    private let listingsService: ListingsService
    
    init(listingsService: ListingsService) {
        self.listingsService = listingsService
    }
    
    func load() async {
        isLoading = true
        error = nil
        defer { isLoading = false }
        
        do {
            lots = try await listingsService.fetchApprovedLots(filters: filters)
        } catch {
            self.error = error.localizedDescription
        }
    }
    
    func applyFilters(_ newFilters: LotFilters) async {
        filters = newFilters
        await load()
    }
    
    func clearFilters() async {
        filters = .default
        await load()
    }
    
    func requestIntro(for lot: Lot) async -> Bool {
        isLoading = true
        error = nil
        defer { isLoading = false }
        
        do {
            _ = try await listingsService.requestIntro(lotId: lot.id)
            return true
        } catch {
            self.error = error.localizedDescription
            return false
        }
    }
    
    func loadLotDetails(id: UUID) async {
        isLoading = true
        error = nil
        defer { isLoading = false }
        
        do {
            selectedLot = try await listingsService.fetchLot(id: id)
        } catch {
            self.error = error.localizedDescription
        }
    }
}
