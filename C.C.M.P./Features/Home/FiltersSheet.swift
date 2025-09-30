import SwiftUI

struct FiltersSheet: View {
    @EnvironmentObject var discoverStore: DiscoverStore
    @Environment(\.dismiss) private var dismiss
    
    @State private var selectedRegion: String?
    @State private var selectedVariety: String = ""
    @State private var selectedMethods: Set<String> = []
    
    var body: some View {
        NavigationStack {
            Form {
                // Region
                Section("Region") {
                    Picker("Select Region", selection: $selectedRegion) {
                        Text("All Regions").tag(nil as String?)
                        ForEach(Config.availableRegions, id: \.self) { region in
                            Text(region).tag(region as String?)
                        }
                    }
                }
                
                // Variety
                Section("Variety") {
                    #if os(iOS)
                    TextField("e.g., Black Krim, Cherokee Purple", text: $selectedVariety)
                        .autocapitalization(.words)
                    #else
                    TextField("e.g., Black Krim, Cherokee Purple", text: $selectedVariety)
                    #endif
                }
                
                // Growing Methods
                Section("Growing Methods") {
                    ForEach(Config.growingMethods, id: \.self) { method in
                        Toggle(method.replacingOccurrences(of: "-", with: " ").capitalized, isOn: Binding(
                            get: { selectedMethods.contains(method) },
                            set: { isOn in
                                if isOn {
                                    selectedMethods.insert(method)
                                } else {
                                    selectedMethods.remove(method)
                                }
                            }
                        ))
                    }
                }
                
                // Harvest Window
                Section("Harvest Window") {
                    Text("Coming soon: Date range picker")
                        .font(.caption)
                        .foregroundColor(.textSecondary)
                }
            }
            .navigationTitle("Filters")
            #if os(iOS)
            .navigationBarTitleDisplayMode(.inline)
            #endif
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .confirmationAction) {
                    Button("Apply") {
                        applyFilters()
                    }
                    .fontWeight(.semibold)
                }
            }
            .onAppear {
                // Load current filters
                selectedRegion = discoverStore.filters.region
                selectedVariety = discoverStore.filters.variety ?? ""
                selectedMethods = Set(discoverStore.filters.growingMethods)
            }
        }
    }
    
    private func applyFilters() {
        let filters = LotFilters(
            region: selectedRegion,
            variety: selectedVariety.isEmpty ? nil : selectedVariety,
            growingMethods: Array(selectedMethods),
            harvestStart: discoverStore.filters.harvestStart,
            harvestEnd: discoverStore.filters.harvestEnd
        )
        
        Task {
            await discoverStore.applyFilters(filters)
            dismiss()
        }
    }
}

#Preview {
    FiltersSheet()
        .environmentObject(DiscoverStore(listingsService: SupabaseListingsService(authService: SupabaseAuthService())))
}
