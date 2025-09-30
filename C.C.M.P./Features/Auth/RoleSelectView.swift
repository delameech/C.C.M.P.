import SwiftUI

struct RoleSelectView: View {
    @EnvironmentObject var authStore: AuthStore
    @State private var selectedRole: UserRole = .buyer
    @State private var navigateToVerification = false
    
    var body: some View {
        VStack(spacing: 32) {
            // Header
            VStack(spacing: 12) {
                Text("Welcome to T.C.M.P.!")
                    .font(.title1)
                    .fontWeight(.bold)
                
                Text("How would you like to participate?")
                    .font(.body)
                    .foregroundColor(.textSecondary)
            }
            .padding(.top, 48)
            
            // Role Cards
            VStack(spacing: 16) {
                RoleCard(
                    role: .buyer,
                    icon: "cart.fill",
                    title: "Buyer",
                    description: "Discover unique, single-source tomatoes from local growers",
                    isSelected: selectedRole == .buyer
                ) {
                    selectedRole = .buyer
                }
                
                RoleCard(
                    role: .grower,
                    icon: "leaf.fill",
                    title: "Grower",
                    description: "Share your harvest with the community and build your reputation",
                    isSelected: selectedRole == .grower
                ) {
                    selectedRole = .grower
                }
            }
            .padding(.horizontal, 24)
            
            Spacer()
            
            // Continue Button
            Button {
                navigateToVerification = true
            } label: {
                Text("Continue")
            }
            .primaryButtonStyle()
            .padding(.horizontal, 32)
            .padding(.bottom, 32)
        }
        .navigationTitle("Choose Your Role")
        #if os(iOS)
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(true)
        #endif
        .navigationDestination(isPresented: $navigateToVerification) {
            VerificationFormView(roleApplied: selectedRole)
        }
    }
}

struct RoleCard: View {
    let role: UserRole
    let icon: String
    let title: String
    let description: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 16) {
                Image(systemName: icon)
                    .font(.system(size: 32))
                    .foregroundColor(isSelected ? .white : .primaryAccent)
                    .frame(width: 60, height: 60)
                    .background(isSelected ? Color.primaryAccent : Color.primaryAccent.opacity(0.1))
                    .cornerRadius(12)
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(.title3)
                        .fontWeight(.semibold)
                        .foregroundColor(.textPrimary)
                    
                    Text(description)
                        .font(.bodySmall)
                        .foregroundColor(.textSecondary)
                        .multilineTextAlignment(.leading)
                }
                
                Spacer()
                
                Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                    .foregroundColor(isSelected ? .primaryAccent : .gray)
                    .font(.title3)
            }
            .padding(16)
            .background(Color.cardBackground)
            .cornerRadius(12)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(isSelected ? Color.primaryAccent : Color.divider, lineWidth: isSelected ? 2 : 1)
            )
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    NavigationStack {
        RoleSelectView()
            .environmentObject(AuthStore(
                authService: SupabaseAuthService(),
                verificationService: SupabaseVerificationService(authService: SupabaseAuthService())
            ))
    }
}
