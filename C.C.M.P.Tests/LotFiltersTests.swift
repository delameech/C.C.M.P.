import XCTest
@testable import C_C_M_P

final class LotFiltersTests: XCTestCase {
    
    func testDefaultFiltersAreInactive() {
        // Given
        let filters = LotFilters.default
        
        // Then
        XCTAssertFalse(filters.isActive)
    }
    
    func testFiltersWithRegionAreActive() {
        // Given
        let filters = LotFilters(
            region: "CO - Rockies",
            variety: nil,
            growingMethods: [],
            harvestStart: nil,
            harvestEnd: nil
        )
        
        // Then
        XCTAssertTrue(filters.isActive)
    }
    
    func testFiltersWithVarietyAreActive() {
        // Given
        let filters = LotFilters(
            region: nil,
            variety: "Black Krim",
            growingMethods: [],
            harvestStart: nil,
            harvestEnd: nil
        )
        
        // Then
        XCTAssertTrue(filters.isActive)
    }
    
    func testFiltersWithMethodsAreActive() {
        // Given
        let filters = LotFilters(
            region: nil,
            variety: nil,
            growingMethods: ["organic"],
            harvestStart: nil,
            harvestEnd: nil
        )
        
        // Then
        XCTAssertTrue(filters.isActive)
    }
}
