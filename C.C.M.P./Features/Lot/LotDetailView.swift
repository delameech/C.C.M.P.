import SwiftUI

struct LotDetailView: View {
    let lot: Lot
    
    @EnvironmentObject var discoverStore: DiscoverStore
    @EnvironmentObject var authStore: AuthStore
    @State private var showRequestConfirmation = false
    @State private var requestSuccess = false
    
    var canRequestIntro: Bool {
        authStore.currentUser?.canRequestIntros == true
    }
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                // Photo Gallery
                TabView {
                    ForEach(lot.photos, id: \.self) { photoUrl in
                        AsyncImage(url: URL(string: photoUrl)) { phase in
                            switch phase {
                            case .success(let image):
                                image
                                    .resizable()
                                    .aspectRatio(contentMode: .fill)
                            default:
                                Rectangle()
                                    .fill(Color.earthBrown.opacity(0.2))
                                    .overlay(
                                        Image(systemName: "photo")
                                            .foregroundColor(.textTertiary)
                                    )
                            }
                        }
                        .frame(height: 300)
                        .clipped()
                    }
                }
                #if os(iOS)
                .tabViewStyle(.page)
                #endif
                .frame(height: 300)
                
                VStack(alignment: .leading, spacing: 20) {
                    // Title & Variety
                    VStack(alignment: .leading, spacing: 8) {
                        Text(lot.title)
                            .font(.title1)
                            .fontWeight(.bold)
                        
                        Text(lot.variety)
                            .font(.title3)
                            .foregroundColor(.secondaryAccent)
                    }
                    
                    // Meta Info
                    VStack(spacing: 12) {
                        InfoRow(icon: "location.fill", label: "Region", value: lot.region ?? "TBD")
                        InfoRow(icon: "calendar", label: "Harvest", value: lot.harvestWindowDisplay)
                        if let quantity = lot.quantityBand {
                            InfoRow(icon: "scalemass.fill", label: "Quantity", value: quantity)
                        }
                    }
                    .padding(16)
                    .background(Color.cardBackgroundSecondary)
                    .cornerRadius(12)
                    
                    // Tasting Notes
                    if let notes = lot.tastingNotes {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Tasting Notes")
                                .font(.title3)
                                .fontWeight(.semibold)
                            
                            Text(notes)
                                .font(.body)
                                .foregroundColor(.textSecondary)
                        }
                    }
                    
                    // Grower Link
                    NavigationLink {
                        // TODO: GrowerProfileView(growerId: lot.growerId)
                        Text("Grower Profile Coming Soon")
                    } label: {
                        HStack {
                            Image(systemName: "person.circle.fill")
                                .foregroundColor(.primaryAccent)
                            Text("View Grower Profile")
                                .font(.body)
                                .foregroundColor(.primaryAccent)
                            Spacer()
                            Image(systemName: "chevron.right")
                                .foregroundColor(.textTertiary)
                        }
                        .padding(16)
                        .background(Color.cardBackgroundSecondary)
                        .cornerRadius(12)
                    }
                    
                    // Request Intro Button
                    if canRequestIntro {
                        Button {
                            showRequestConfirmation = true
                        } label: {
                            Text("Request Introduction")
                                .frame(maxWidth: .infinity)
                        }
                        .primaryButtonStyle()
                    } else {
                        VStack(spacing: 8) {
                            Text("Verification Required")
                                .font(.bodySmall)
                                .foregroundColor(.textSecondary)
                            
                            Text("Complete your profile verification to request introductions")
                                .font(.caption)
                                .foregroundColor(.textTertiary)
                                .multilineTextAlignment(.center)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(16)
                        .background(Color.orange.opacity(0.1))
                        .cornerRadius(12)
                    }
                }
                .padding(.horizontal)
                .padding(.bottom, 32)
            }
        }
        .navigationTitle("Lot Details")
        #if os(iOS)
        .navigationBarTitleDisplayMode(.inline)
        #endif
        .alert("Request Introduction?", isPresented: $showRequestConfirmation) {
            Button("Cancel", role: .cancel) {}
            Button("Request") {
                Task {
                    let success = await discoverStore.requestIntro(for: lot)
                    if success {
                        requestSuccess = true
                    }
                }
            }
        } message: {
            Text("Your regional rep will receive your request and facilitate an introduction with the grower.")
        }
        .alert("Request Sent!", isPresented: $requestSuccess) {
            Button("OK") {}
        } message: {
            Text("Your regional rep will reach out soon to coordinate the introduction. Check your Inbox for updates.")
        }
    }
}

struct InfoRow: View {
    let icon: String
    let label: String
    let value: String
    
    var body: some View {
        HStack {
            Label(label, systemImage: icon)
                .font(.bodySmall)
                .foregroundColor(.textSecondary)
            
            Spacer()
            
            Text(value)
                .font(.bodySmall)
                .fontWeight(.medium)
                .foregroundColor(.textPrimary)
        }
    }
}

#Preview {
    NavigationStack {
        LotDetailView(lot: Lot(
            id: UUID(),
            growerId: UUID(),
            title: "Black Krim - Alpine Harvest",
            variety: "Black Krim",
            quantityBand: "Small Batch (10-15 lbs)",
            harvestWindow: nil,
            tastingNotes: "Deep, smoky flavor with subtle sweetness. High-altitude sun creates concentrated sugars. Perfect for fresh eating.",
            priceVisibility: "verified_only",
            region: "CO - Rockies",
            photos: ["https://placehold.co/600x400"],
            status: .approved,
            createdAt: Date(),
            updatedAt: Date()
        ))
        .environmentObject(DiscoverStore(listingsService: SupabaseListingsService(authService: SupabaseAuthService())))
        .environmentObject(AuthStore(
            authService: SupabaseAuthService(),
            verificationService: SupabaseVerificationService(authService: SupabaseAuthService())
        ))
    }
}
