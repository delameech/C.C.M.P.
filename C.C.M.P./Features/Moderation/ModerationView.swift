import SwiftUI

struct ModerationView: View {
    @EnvironmentObject var moderationStore: ModerationStore
    @EnvironmentObject var authStore: AuthStore
    
    var canModerate: Bool {
        authStore.currentUser?.canModerate == true
    }
    
    var body: some View {
        NavigationStack {
            List {
                if !canModerate {
                    Section {
                        Text("You don't have moderation permissions")
                            .foregroundColor(.textSecondary)
                    }
                } else {
                    Section("Pending Lots") {
                        NavigationLink {
                            PendingLotsView()
                        } label: {
                            HStack {
                                Label("Review Lots", systemImage: "doc.text.magnifyingglass")
                                Spacer()
                                if !moderationStore.pendingLots.isEmpty {
                                    Text("\(moderationStore.pendingLots.count)")
                                        .font(.caption)
                                        .padding(.horizontal, 8)
                                        .padding(.vertical, 4)
                                        .background(Color.orange)
                                        .foregroundColor(.white)
                                        .cornerRadius(12)
                                }
                            }
                        }
                    }
                    
                    Section("Verifications") {
                        NavigationLink {
                            PendingVerificationsView()
                        } label: {
                            HStack {
                                Label("Review Applications", systemImage: "person.badge.shield.checkmark")
                                Spacer()
                                if !moderationStore.pendingVerifications.isEmpty {
                                    Text("\(moderationStore.pendingVerifications.count)")
                                        .font(.caption)
                                        .padding(.horizontal, 8)
                                        .padding(.vertical, 4)
                                        .background(Color.orange)
                                        .foregroundColor(.white)
                                        .cornerRadius(12)
                                }
                            }
                        }
                    }
                    
                    Section("Flags") {
                        NavigationLink {
                            PendingFlagsView()
                        } label: {
                            HStack {
                                Label("Resolve Flags", systemImage: "flag")
                                Spacer()
                                if !moderationStore.pendingFlags.isEmpty {
                                    Text("\(moderationStore.pendingFlags.count)")
                                        .font(.caption)
                                        .padding(.horizontal, 8)
                                        .padding(.vertical, 4)
                                        .background(Color.red)
                                        .foregroundColor(.white)
                                        .cornerRadius(12)
                                }
                            }
                        }
                    }
                    
                    Section("Audit") {
                        NavigationLink {
                            AuditLogView()
                        } label: {
                            Label("Audit Log", systemImage: "list.bullet.clipboard")
                        }
                    }
                }
            }
            .navigationTitle("Moderation")
            .task {
                if canModerate {
                    await moderationStore.loadPendingLots()
                    await moderationStore.loadPendingVerifications()
                    await moderationStore.loadPendingFlags()
                }
            }
        }
    }
}

struct PendingLotsView: View {
    @EnvironmentObject var moderationStore: ModerationStore
    
    var body: some View {
        List(moderationStore.pendingLots) { lot in
            VStack(alignment: .leading, spacing: 8) {
                Text(lot.title)
                    .font(.body)
                    .fontWeight(.medium)
                
                Text(lot.variety)
                    .font(.bodySmall)
                    .foregroundColor(.textSecondary)
                
                HStack {
                    Button("Approve") {
                        Task {
                            _ = await moderationStore.reviewLot(id: lot.id, action: "approve", notes: nil)
                        }
                    }
                    .buttonStyle(.bordered)
                    .tint(.green)
                    
                    Button("Reject") {
                        Task {
                            _ = await moderationStore.reviewLot(id: lot.id, action: "reject", notes: nil)
                        }
                    }
                    .buttonStyle(.bordered)
                    .tint(.red)
                }
            }
            .padding(.vertical, 4)
        }
        .navigationTitle("Pending Lots")
    }
}

struct PendingVerificationsView: View {
    @EnvironmentObject var moderationStore: ModerationStore
    
    var body: some View {
        List(moderationStore.pendingVerifications) { app in
            VStack(alignment: .leading, spacing: 8) {
                Text("User: \(app.userId.uuidString.prefix(8))...")
                    .font(.body)
                    .fontWeight(.medium)
                
                Text("Role: \(app.roleApplied.displayName)")
                    .font(.bodySmall)
                    .foregroundColor(.textSecondary)
                
                if let refs = app.referencesText {
                    Text(refs)
                        .font(.caption)
                        .foregroundColor(.textSecondary)
                        .lineLimit(2)
                }
                
                HStack {
                    Button("Approve") {
                        Task {
                            _ = await moderationStore.reviewVerification(id: app.id, action: "approve", notes: nil)
                        }
                    }
                    .buttonStyle(.bordered)
                    .tint(.green)
                    
                    Button("Decline") {
                        Task {
                            _ = await moderationStore.reviewVerification(id: app.id, action: "decline", notes: nil)
                        }
                    }
                    .buttonStyle(.bordered)
                    .tint(.red)
                }
            }
            .padding(.vertical, 4)
        }
        .navigationTitle("Pending Verifications")
    }
}

struct PendingFlagsView: View {
    @EnvironmentObject var moderationStore: ModerationStore
    
    var body: some View {
        List(moderationStore.pendingFlags) { flag in
            VStack(alignment: .leading, spacing: 8) {
                Text("\(flag.targetType.displayName) Flagged")
                    .font(.body)
                    .fontWeight(.medium)
                
                Text(flag.reason)
                    .font(.bodySmall)
                    .foregroundColor(.textSecondary)
                
                Button("Resolve") {
                    Task {
                        _ = await moderationStore.resolveFlag(id: flag.id, action: "dismiss", notes: nil)
                    }
                }
                .buttonStyle(.bordered)
            }
            .padding(.vertical, 4)
        }
        .navigationTitle("Pending Flags")
    }
}

struct AuditLogView: View {
    @EnvironmentObject var moderationStore: ModerationStore
    
    var body: some View {
        List(moderationStore.auditLogs) { log in
            VStack(alignment: .leading, spacing: 4) {
                Text(log.action)
                    .font(.body)
                    .fontWeight(.medium)
                
                if let subjectType = log.subjectType {
                    Text(subjectType)
                        .font(.caption)
                        .foregroundColor(.textSecondary)
                }
                
                Text(log.createdAt, style: .relative)
                    .font(.caption)
                    .foregroundColor(.textTertiary)
            }
            .padding(.vertical, 4)
        }
        .navigationTitle("Audit Log")
        .task {
            await moderationStore.loadAuditLogs()
        }
    }
}

#Preview {
    ModerationView()
        .environmentObject(ModerationStore(
            moderationService: SupabaseModerationService(authService: SupabaseAuthService()),
            verificationService: SupabaseVerificationService(authService: SupabaseAuthService())
        ))
        .environmentObject(AuthStore(
            authService: SupabaseAuthService(),
            verificationService: SupabaseVerificationService(authService: SupabaseAuthService())
        ))
}
