import SwiftUI

struct AuthView: View {
    @StateObject private var authViewModel = AuthViewModel()
    @State private var email = ""
    @State private var password = ""
    @State private var isSignUp = false
    
    var body: some View {
        NavigationStack {
            ZStack {
                LuxuryGradients.blackGradient
                    .ignoresSafeArea()
                
                VStack(spacing: 32) {
                    // Logo/Title
                    VStack(spacing: 16) {
                        Image(systemName: "car.fill")
                            .font(.system(size: 80))
                            .foregroundColor(LuxuryColors.gold)
                        
                        Text("LimoApp")
                            .font(LuxuryFonts.elegantDisplay)
                            .foregroundColor(LuxuryColors.platinum)
                        
                        Text("Premium Limousine Service")
                            .font(LuxuryFonts.body)
                            .foregroundColor(LuxuryColors.silver)
                    }
                    
                    // Auth Form
                    VStack(spacing: 20) {
                        // Email Field
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Email")
                                .font(LuxuryFonts.callout)
                                .foregroundColor(LuxuryColors.platinum)
                            
                            TextField("Enter your email", text: $email)
                                .textFieldStyle(LuxuryTextFieldStyle())
                                .keyboardType(.emailAddress)
                                .autocapitalization(.none)
                        }
                        
                        // Password Field
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Password")
                                .font(LuxuryFonts.callout)
                                .foregroundColor(LuxuryColors.platinum)
                            
                            SecureField("Enter your password", text: $password)
                                .textFieldStyle(LuxuryTextFieldStyle())
                        }
                        
                        // Auth Button
                        Button(action: {
                            Task {
                                if isSignUp {
                                    await authViewModel.signUp(email: email, password: password)
                                } else {
                                    await authViewModel.signIn(email: email, password: password)
                                }
                            }
                        }) {
                            HStack {
                                if authViewModel.isLoading {
                                    ProgressView()
                                        .progressViewStyle(CircularProgressViewStyle(tint: LuxuryColors.deepBlack))
                                        .scaleEffect(0.8)
                                } else {
                                    Text(isSignUp ? "Sign Up" : "Sign In")
                                        .font(LuxuryFonts.luxuryButton)
                                }
                            }
                        }
                        .luxuryButton(variant: .primary, size: .large)
                        .disabled(authViewModel.isLoading || email.isEmpty || password.isEmpty)
                        
                        // Toggle Auth Mode
                        Button(action: {
                            isSignUp.toggle()
                            authViewModel.errorMessage = nil
                        }) {
                            Text(isSignUp ? "Already have an account? Sign In" : "Don't have an account? Sign Up")
                                .font(LuxuryFonts.callout)
                                .foregroundColor(LuxuryColors.gold)
                        }
                    }
                    .padding(.horizontal, 32)
                    
                    // Error Message
                    if let errorMessage = authViewModel.errorMessage {
                        Text(errorMessage)
                            .font(LuxuryFonts.caption)
                            .foregroundColor(LuxuryColors.error)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 32)
                    }
                    
                    Spacer()
                }
                .padding(.top, 60)
            }
        }
    }
}

// MARK: - Auth ViewModel
@MainActor
class AuthViewModel: ObservableObject {
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var isAuthenticated = false
    
    init() {
        checkAuthState()
        listenToAuthChanges()
    }
    
    private func checkAuthState() {
        Task {
            isAuthenticated = await SupabaseManager.shared.getCurrentUser()
        }
    }
    
    private func listenToAuthChanges() {
        Task {
            for await isAuth in SupabaseManager.shared.listenToAuthChanges() {
                await MainActor.run {
                    isAuthenticated = isAuth
                }
            }
        }
    }
    
    func signUp(email: String, password: String) async {
        isLoading = true
        errorMessage = nil
        
        do {
            try await SupabaseManager.shared.signUp(email: email, password: password)
            isAuthenticated = true
        } catch {
            errorMessage = "Sign up failed: \(error.localizedDescription)"
        }
        
        isLoading = false
    }
    
    func signIn(email: String, password: String) async {
        isLoading = true
        errorMessage = nil
        
        do {
            try await SupabaseManager.shared.signIn(email: email, password: password)
            isAuthenticated = true
        } catch {
            errorMessage = "Sign in failed: \(error.localizedDescription)"
        }
        
        isLoading = false
    }
    
    func signOut() async {
        do {
            try await SupabaseManager.shared.signOut()
            isAuthenticated = false
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}

// MARK: - Luxury Text Field Style
struct LuxuryTextFieldStyle: TextFieldStyle {
    func _body(configuration: TextField<Self._Label>) -> some View {
        configuration
            .font(LuxuryFonts.body)
            .foregroundColor(LuxuryColors.platinum)
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(LuxuryColors.charcoal)
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(LuxuryColors.glassBorder, lineWidth: 1)
                    )
            )
    }
}

#Preview {
    AuthView()
}