import SwiftUI

struct OTPView: View {
    let email: String
    
    @EnvironmentObject var authStore: AuthStore
    @State private var otp = ""
    @State private var navigateToRoleSelect = false
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        VStack(spacing: 32) {
            Spacer()
            
            // Header
            VStack(spacing: 12) {
                Image(systemName: "envelope.badge.shield.half.filled")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 80, height: 80)
                    .foregroundColor(.primaryAccent)
                
                Text("Check your email")
                    .font(.title1)
                    .fontWeight(.bold)
                
                Text("We sent a 6-digit code to\n\(email)")
                    .font(.body)
                    .multilineTextAlignment(.center)
                    .foregroundColor(.textSecondary)
            }
            
            Spacer()
            
            // OTP Input
            VStack(spacing: 16) {
                #if os(iOS)
                TextField("000000", text: $otp)
                    .keyboardType(.numberPad)
                    .textContentType(.oneTimeCode)
                    .multilineTextAlignment(.center)
                    .font(.system(size: 32, weight: .medium, design: .rounded))
                    .padding()
                    .background(Color.cardBackgroundSecondary)
                    .cornerRadius(12)
                    .padding(.horizontal, 32)
                #else
                TextField("000000", text: $otp)
                    .multilineTextAlignment(.center)
                    .font(.system(size: 32, weight: .medium, design: .rounded))
                    .padding()
                    .background(Color.cardBackgroundSecondary)
                    .cornerRadius(12)
                    .padding(.horizontal, 32)
                #endif
                
                Button {
                    Task {
                        let success = await authStore.verifyOTP(email: email, otp: otp)
                        if success {
                            navigateToRoleSelect = true
                        }
                    }
                } label: {
                    if authStore.isLoading {
                        ProgressView()
                            .tint(.white)
                    } else {
                        Text("Verify Code")
                    }
                }
                .primaryButtonStyle()
                .disabled(otp.count < 6 || authStore.isLoading)
                
                if let error = authStore.error {
                    Text(error)
                        .font(.caption)
                        .foregroundColor(.red)
                }
            }
            
            // Resend
            Button {
                Task {
                    await authStore.sendOTP(email: email)
                }
            } label: {
                Text("Didn't receive it? Resend code")
                    .font(.bodySmall)
                    .foregroundColor(.primaryAccent)
            }
            .padding(.bottom, 32)
        }
        .navigationTitle("Verify Email")
        #if os(iOS)
        .navigationBarTitleDisplayMode(.inline)
        #endif
        .navigationDestination(isPresented: $navigateToRoleSelect) {
            RoleSelectView()
        }
    }
}

#Preview {
    NavigationStack {
        OTPView(email: "test@example.com")
            .environmentObject(AuthStore(
                authService: SupabaseAuthService(),
                verificationService: SupabaseVerificationService(authService: SupabaseAuthService())
            ))
    }
}
