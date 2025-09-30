import SwiftUI

struct ProfileView: View {
    @EnvironmentObject var authStore: AuthStore
    @EnvironmentObject var profileStore: ProfileStore
    @State private var showCreateLot = false
    
    var body: some View {
        NavigationStack {
            List {
                // User Info
                Section {
                    HStack {
                        Image(systemName: "person.circle.fill")
                            .font(.system(size: 60))
                            .foregroundColor(.primaryAccent)
                        
                        VStack(alignment: .leading, spacing: 4) {
                            Text(authStore.currentUser?.displayHandle ?? "User")
                                .font(.title3)
                                .fontWeight(.semibold)
                            
                            Text(authStore.currentUser?.role.displayName ?? "")
                                .font(.bodySmall)
                                .foregroundColor(.textSecondary)
                            
                            HStack(spacing: 8) {
                                Image(systemName: authStore.currentUser?.verified == true ? "checkmark.seal.fill" : "clock.fill")
                                    .font(.caption)
                                Text(authStore.currentUser?.verificationStatus.displayName ?? "")
                                    .font(.caption)
                            }
                            .foregroundColor(authStore.currentUser?.verified == true ? .green : .orange)
                        }
                    }
                    .padding(.vertical, 8)
                }
                
                // Grower-specific
                if profileStore.isGrower {
                    Section("My Grower Profile") {
                        if profileStore.growerProfile != nil {
                            NavigationLink("Edit Profile") {
                                Text("Edit Grower Profile - Coming Soon")
                            }
                        } else {
                            Button("Create Grower Profile") {
                                // TODO: Navigate to create profile
                            }
                        }
                    }
                    
                    Section {
                        Button {
                            showCreateLot = true
                        } label: {
                            Label("Submit New Lot", systemImage: "plus.circle.fill")
                                .foregroundColor(.primaryAccent)
                        }
                    }
                    
                    Section("My Lots") {
                        if profileStore.myLots.isEmpty {
                            Text("No lots yet")
                                .font(.bodySmall)
                                .foregroundColor(.textSecondary)
                        } else {
                            ForEach(profileStore.myLots) { lot in
                                HStack {
                                    VStack(alignment: .leading, spacing: 4) {
                                        Text(lot.title)
                                            .font(.body)
                                        Text(lot.status.displayName)
                                            .font(.caption)
                                            .foregroundColor(.textSecondary)
                                    }
                                    
                                    Spacer()
                                    
                                    StatusChip(status: lot.status)
                                }
                            }
                        }
                    }
                }
                
                // Settings
                Section("Settings") {
                    NavigationLink("Account Settings") {
                        Text("Account Settings - Coming Soon")
                    }
                    
                    NavigationLink("Privacy & Safety") {
                        Text("Privacy & Safety - Coming Soon")
                    }
                    
                    NavigationLink("About T.C.M.P.") {
                        AboutView()
                    }
                }
                
                // Sign Out
                Section {
                    Button(role: .destructive) {
                        Task {
                            await authStore.signOut()
                        }
                    } label: {
                        Text("Sign Out")
                    }
                }
            }
            .navigationTitle("Profile")
            .sheet(isPresented: $showCreateLot) {
                CreateLotView()
            }
            .task {
                if profileStore.isGrower {
                    await profileStore.loadProfile()
                    await profileStore.loadMyLots()
                }
            }
        }
    }
}

struct StatusChip: View {
    let status: LotStatus
    
    var body: some View {
        Text(status.displayName)
            .font(.caption)
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(chipColor)
            .foregroundColor(.white)
            .cornerRadius(4)
    }
    
    var chipColor: Color {
        switch status {
        case .approved: return .statusApproved
        case .pendingReview: return .statusPending
        case .rejected: return .statusRejected
        case .draft, .archived: return .statusDraft
        }
    }
}

struct AboutView: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                Text("About T.C.M.P.")
                    .font(.title1)
                    .fontWeight(.bold)
                    .padding(.bottom, 8)
                
                Text("Tomato Collective of Medical Patients")
                    .font(.title3)
                    .foregroundColor(.textSecondary)
                
                Text("""
T.C.M.P. connects home tomato growers with local enthusiasts through a curated, rep-mediated marketplace.

Our mission is to create a safer, reputation-driven hub for unique, single-source tomato experiences—especially small-batch mountain growers in Colorado.

All growers are manually approved by our Review Team, and regional reps facilitate introductions to ensure quality and trust.
""")
                    .font(.body)
                    .foregroundColor(.textPrimary)
                
                VStack(alignment: .leading, spacing: 12) {
                    InfoLabel(icon: "leaf.circle.fill", text: "Curated Community")
                    InfoLabel(icon: "checkmark.seal.fill", text: "Verified Growers")
                    InfoLabel(icon: "person.2.fill", text: "Rep-Mediated Intros")
                    InfoLabel(icon: "star.fill", text: "Reputation-Driven")
                }
                .padding(.vertical)
                
                Text("Version \(Config.appVersion)")
                    .font(.caption)
                    .foregroundColor(.textTertiary)
            }
            .padding()
        }
        .navigationTitle("About")
    }
}

struct InfoLabel: View {
    let icon: String
    let text: String
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .foregroundColor(.primaryAccent)
            Text(text)
                .font(.body)
        }
    }
}

#Preview {
    ProfileView()
        .environmentObject(AuthStore(
            authService: SupabaseAuthService(),
            verificationService: SupabaseVerificationService(authService: SupabaseAuthService())
        ))
        .environmentObject(ProfileStore(
            listingsService: SupabaseListingsService(authService: SupabaseAuthService()),
            authService: SupabaseAuthService()
        ))
}
