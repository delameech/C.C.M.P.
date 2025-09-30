import SwiftUI

struct VerificationFormView: View {
    let roleApplied: UserRole
    
    @EnvironmentObject var authStore: AuthStore
    @State private var displayHandle = ""
    @State private var referencesText = ""
    @State private var isSubmitting = false
    @State private var showSuccess = false
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                // Header
                VStack(alignment: .leading, spacing: 8) {
                    Text("Verification Required")
                        .font(.title1)
                        .fontWeight(.bold)
                    
                    Text("T.C.M.P. is a curated community. Tell us a bit about yourself to get verified.")
                        .font(.body)
                        .foregroundColor(.textSecondary)
                }
                .padding(.horizontal, 24)
                .padding(.top, 24)
                
                // Form
                VStack(alignment: .leading, spacing: 20) {
                    // Display Handle
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Pseudonym (Public)")
                            .font(.bodySmall)
                            .fontWeight(.semibold)
                        
                        #if os(iOS)
                        TextField("e.g., MountainTomato", text: $displayHandle)
                            .textFieldStyle(.roundedBorder)
                            .autocapitalization(.none)
                        #else
                        TextField("e.g., MountainTomato", text: $displayHandle)
                            .textFieldStyle(.roundedBorder)
                        #endif
                        
                        Text("This will be your public name in the community")
                            .font(.caption)
                            .foregroundColor(.textTertiary)
                    }
                    
                    // References
                    VStack(alignment: .leading, spacing: 8) {
                        Text("References & Context")
                            .font(.bodySmall)
                            .fontWeight(.semibold)
                        
                        TextEditor(text: $referencesText)
                            .frame(height: 120)
                            .padding(8)
                            #if os(iOS)
                            .background(Color(uiColor: .systemGray6))
                            #else
                            .background(Color(white: 0.95))
                            #endif
                            .cornerRadius(8)
                        
                        Text(roleApplied == .grower
                             ? "Tell us about your growing experience, location, methods, and any references from the community."
                             : "Tell us why you're interested in T.C.M.P. and any references from existing members.")
                            .font(.caption)
                            .foregroundColor(.textTertiary)
                    }
                    
                    // Info Box
                    HStack(spacing: 12) {
                        Image(systemName: "info.circle.fill")
                            .foregroundColor(.mountainBlue)
                        
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Review Process")
                                .font(.captionBold)
                            
                            Text("Our Review Team will evaluate your application within 2-3 business days. You'll be notified via email.")
                                .font(.caption)
                                .foregroundColor(.textSecondary)
                        }
                    }
                    .padding(12)
                    .background(Color.mountainBlue.opacity(0.1))
                    .cornerRadius(8)
                }
                .padding(.horizontal, 24)
                
                Spacer(minLength: 32)
                
                // Submit Button
                Button {
                    Task {
                        isSubmitting = true
                        // First update profile with handle
                        _ = await authStore.updateProfile(displayHandle: displayHandle, bio: nil)
                        
                        // Then submit verification
                        let draft = VerificationDraft(
                            roleApplied: roleApplied,
                            referencesText: referencesText
                        )
                        let success = await authStore.submitVerification(draft)
                        isSubmitting = false
                        
                        if success {
                            showSuccess = true
                        }
                    }
                } label: {
                    if isSubmitting {
                        ProgressView()
                            .tint(.white)
                    } else {
                        Text("Submit for Review")
                    }
                }
                .primaryButtonStyle()
                .disabled(displayHandle.isEmpty || referencesText.count < 20 || isSubmitting)
                .padding(.horizontal, 32)
                
                if let error = authStore.error {
                    Text(error)
                        .font(.caption)
                        .foregroundColor(.red)
                        .padding(.horizontal, 32)
                }
            }
        }
        .navigationTitle("Verification")
        #if os(iOS)
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(true)
        #endif
        .alert("Application Submitted!", isPresented: $showSuccess) {
            Button("OK") {
                // Navigate to main app (will show limited state until verified)
                dismiss()
            }
        } message: {
            Text("Your verification application has been submitted. You'll receive an email once it's reviewed. You can browse the community with limited access while pending.")
        }
    }
}

#Preview {
    NavigationStack {
        VerificationFormView(roleApplied: .buyer)
            .environmentObject(AuthStore(
                authService: SupabaseAuthService(),
                verificationService: SupabaseVerificationService(authService: SupabaseAuthService())
            ))
    }
}
