import SwiftUI

struct HomeFeedView: View {
    @EnvironmentObject var discoverStore: DiscoverStore
    @EnvironmentObject var authStore: AuthStore
    @State private var showFilters = false
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    // Verification Banner
                    if let user = authStore.currentUser, !user.isVerified {
                        VerificationBannerView(status: user.verificationStatus)
                            .padding(.horizontal)
                    }
                    
                    // Filter Bar
                    FilterBarView(
                        isActive: discoverStore.filters.isActive,
                        onTap: { showFilters = true },
                        onClear: { Task { await discoverStore.clearFilters() } }
                    )
                    .padding(.horizontal)
                    
                    // Lots Feed
                    if discoverStore.isLoading && discoverStore.lots.isEmpty {
                        ProgressView()
                            .padding(.top, 100)
                    } else if discoverStore.lots.isEmpty {
                        EmptyStateView(
                            icon: "leaf.circle",
                            title: "No Lots Available",
                            message: "Check back soon for new tomato harvests!"
                        )
                        .padding(.top, 100)
                    } else {
                        LazyVStack(spacing: 16) {
                            ForEach(discoverStore.lots) { lot in
                                NavigationLink(value: lot) {
                                    LotCardView(lot: lot)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding(.horizontal)
                    }
                }
                .padding(.vertical)
            }
            .navigationTitle("Discover")
            .navigationDestination(for: Lot.self) { lot in
                LotDetailView(lot: lot)
            }
            .sheet(isPresented: $showFilters) {
                FiltersSheet()
            }
            .refreshable {
                await discoverStore.load()
            }
            .task {
                if discoverStore.lots.isEmpty {
                    await discoverStore.load()
                }
            }
        }
    }
}

struct FilterBarView: View {
    let isActive: Bool
    let onTap: () -> Void
    let onClear: () -> Void
    
    var body: some View {
        HStack {
            Button(action: onTap) {
                HStack {
                    Image(systemName: "slider.horizontal.3")
                    Text("Filters")
                    if isActive {
                        Circle()
                            .fill(Color.primaryAccent)
                            .frame(width: 8, height: 8)
                    }
                }
                .font(.body)
                .foregroundColor(.textPrimary)
                .padding(.horizontal, 16)
                .padding(.vertical, 10)
                .background(Color.cardBackgroundSecondary)
                .cornerRadius(20)
            }
            
            Spacer()
            
            if isActive {
                Button(action: onClear) {
                    Text("Clear")
                        .font(.bodySmall)
                        .foregroundColor(.primaryAccent)
                }
            }
        }
    }
}

struct VerificationBannerView: View {
    let status: VerificationStatus
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: status == .pending ? "clock.fill" : "exclamationmark.triangle.fill")
                .foregroundColor(status == .pending ? .orange : .red)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(status == .pending ? "Verification Pending" : "Verification Required")
                    .font(.captionBold)
                
                Text(status == .pending
                     ? "Your application is under review. Limited browsing available."
                     : "Complete verification to request introductions.")
                    .font(.caption)
                    .foregroundColor(.textSecondary)
            }
            
            Spacer()
        }
        .padding(12)
        .background(status == .pending ? Color.orange.opacity(0.1) : Color.red.opacity(0.1))
        .cornerRadius(8)
    }
}

#Preview {
    HomeFeedView()
        .environmentObject(DiscoverStore(listingsService: SupabaseListingsService(authService: SupabaseAuthService())))
        .environmentObject(AuthStore(
            authService: SupabaseAuthService(),
            verificationService: SupabaseVerificationService(authService: SupabaseAuthService())
        ))
}
