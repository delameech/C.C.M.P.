import SwiftUI

struct WelcomeView: View {
    @EnvironmentObject var authStore: AuthStore
    @State private var email = ""
    @State private var showOTPView = false
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 32) {
                Spacer()
                
                // Logo and Title
                VStack(spacing: 16) {
                    Image(systemName: "leaf.circle.fill")
                        .resizable()
                        .frame(width: 100, height: 100)
                        .foregroundColor(.tomatoRed)
                    
                    Text("T.C.M.P.")
                        .font(.largeTitle)
                        .fontWeight(.bold)
                    
                    Text("Tomato Collective of\nMedical Patients")
                        .font(.title3)
                        .multilineTextAlignment(.center)
                        .foregroundColor(.textSecondary)
                }
                
                // Tagline
                Text("Connecting mountain growers with local tomato enthusiasts through curated, rep-mediated introductions")
                    .font(.body)
                    .multilineTextAlignment(.center)
                    .foregroundColor(.textSecondary)
                    .padding(.horizontal, 32)
                
                Spacer()
                
                // Email Input
                VStack(spacing: 16) {
                    #if os(iOS)
                    TextField("Email address", text: $email)
                        .textFieldStyle(.roundedBorder)
                        .textContentType(.emailAddress)
                        .autocapitalization(.none)
                        .keyboardType(.emailAddress)
                        .padding(.horizontal, 32)
                    #else
                    TextField("Email address", text: $email)
                        .textFieldStyle(.roundedBorder)
                        .padding(.horizontal, 32)
                    #endif
                    
                    Button {
                        Task {
                            await authStore.sendOTP(email: email)
                            if authStore.error == nil {
                                showOTPView = true
                            }
                        }
                    } label: {
                        if authStore.isLoading {
                            ProgressView()
                                .tint(.white)
                        } else {
                            Text("Continue with Email")
                        }
                    }
                    .primaryButtonStyle()
                    .disabled(email.isEmpty || authStore.isLoading)
                    
                    if let error = authStore.error {
                        Text(error)
                            .font(.caption)
                            .foregroundColor(.red)
                    }
                }
                
                // Privacy Note
                Text("We'll send you a one-time code. No passwords, no spam.")
                    .font(.caption)
                    .foregroundColor(.textTertiary)
                
                // Debug Bypass Button (DEBUG builds only)
                #if DEBUG
                VStack(spacing: 8) {
                    Divider()
                        .padding(.vertical, 16)
                    
                    Text("🚧 DEBUG MODE")
                        .font(.caption)
                        .foregroundColor(.orange)
                    
                    HStack(spacing: 12) {
                        Button("Buyer") {
                            authStore.debugBypassAuth(role: .buyer, verified: true)
                        }
                        .buttonStyle(.bordered)
                        .tint(.green)
                        
                        Button("Grower") {
                            authStore.debugBypassAuth(role: .grower, verified: true)
                        }
                        .buttonStyle(.bordered)
                        .tint(.blue)
                        
                        Button("Rep") {
                            authStore.debugBypassAuth(role: .rep, verified: true)
                        }
                        .buttonStyle(.bordered)
                        .tint(.purple)
                        
                        Button("Review") {
                            authStore.debugBypassAuth(role: .review, verified: true)
                        }
                        .buttonStyle(.bordered)
                        .tint(.orange)
                    }
                    .font(.caption)
                    
                    Text("Skip email verification for testing")
                        .font(.caption2)
                        .foregroundColor(.textTertiary)
                }
                #endif
                
                Spacer()
                    .frame(height: 32)
            }
            .navigationDestination(isPresented: $showOTPView) {
                OTPView(email: email)
            }
        }
    }
}

#Preview {
    WelcomeView()
        .environmentObject(AuthStore(
            authService: SupabaseAuthService(),
            verificationService: SupabaseVerificationService(authService: SupabaseAuthService())
        ))
}
