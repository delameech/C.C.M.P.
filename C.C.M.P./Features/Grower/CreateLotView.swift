import SwiftUI
import PhotosUI

struct CreateLotView: View {
    @EnvironmentObject var profileStore: ProfileStore
    @Environment(\.dismiss) private var dismiss
    
    @State private var title = ""
    @State private var variety = ""
    @State private var quantityBand = ""
    @State private var tastingNotes = ""
    @State private var selectedRegion = Config.availableRegions.first ?? ""
    @State private var harvestStart = Date()
    @State private var harvestEnd = Date().addingTimeInterval(86400 * 30)
    @State private var selectedPhotos: [PhotosPickerItem] = []
    @State private var photoUrls: [String] = []
    @State private var showSuccess = false
    
    var isValid: Bool {
        !title.isEmpty && !variety.isEmpty && !quantityBand.isEmpty
    }
    
    var body: some View {
        NavigationStack {
            Form {
                Section("Basic Information") {
                    #if os(iOS)
                    TextField("Lot Title", text: $title)
                        .autocapitalization(.words)
                    
                    TextField("Variety", text: $variety)
                        .autocapitalization(.words)
                    #else
                    TextField("Lot Title", text: $title)
                    
                    TextField("Variety", text: $variety)
                    #endif
                    
                    Picker("Region", selection: $selectedRegion) {
                        ForEach(Config.availableRegions, id: \.self) { region in
                            Text(region).tag(region)
                        }
                    }
                    
                    TextField("Quantity Band (e.g., 'Small Batch 10-15 lbs')", text: $quantityBand)
                }
                
                Section("Harvest Window") {
                    DatePicker("Start Date", selection: $harvestStart, displayedComponents: .date)
                    DatePicker("End Date", selection: $harvestEnd, displayedComponents: .date)
                }
                
                Section {
                    TextEditor(text: $tastingNotes)
                        .frame(height: 100)
                } header: {
                    Text("Tasting Notes")
                } footer: {
                    Text("Describe the flavor profile, texture, and best uses")
                }
                
                Section {
                    PhotosPicker(selection: $selectedPhotos, maxSelectionCount: Config.maxPhotosPerLot, matching: .images) {
                        Label("Add Photos", systemImage: "photo.on.rectangle.angled")
                    }
                    
                    if !photoUrls.isEmpty {
                        Text("\(photoUrls.count) photo(s) selected")
                            .font(.caption)
                            .foregroundColor(.textSecondary)
                    }
                } header: {
                    Text("Photos")
                } footer: {
                    Text("Add up to \(Config.maxPhotosPerLot) photos")
                }
            }
            .navigationTitle("New Lot")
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
                    Button("Submit") {
                        submitLot()
                    }
                    .disabled(!isValid || profileStore.isLoading)
                }
            }
            .alert("Lot Submitted!", isPresented: $showSuccess) {
                Button("OK") {
                    dismiss()
                }
            } message: {
                Text("Your lot has been submitted for review. The Review Team will evaluate it and you'll be notified once approved.")
            }
        }
    }
    
    private func submitLot() {
        // TODO: Upload photos to Supabase Storage and get URLs
        // For now, use placeholder URLs
        let placeholders = ["https://placehold.co/600x400/tomato/FFF"]
        
        let draft = LotDraft(
            title: title,
            variety: variety,
            quantityBand: quantityBand,
            harvestWindow: DateRange(start: harvestStart, end: harvestEnd),
            tastingNotes: tastingNotes,
            region: selectedRegion,
            photos: photoUrls.isEmpty ? placeholders : photoUrls
        )
        
        Task {
            let success = await profileStore.submitLot(draft)
            if success {
                showSuccess = true
            }
        }
    }
}

#Preview {
    CreateLotView()
        .environmentObject(ProfileStore(
            listingsService: SupabaseListingsService(authService: SupabaseAuthService()),
            authService: SupabaseAuthService()
        ))
}
