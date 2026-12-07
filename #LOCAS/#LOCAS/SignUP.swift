import SwiftUI

struct SignUP: View {
    @FocusState var isActive
    @Binding var email:String
    @Binding var password:String
    @Binding var Remember: Bool
    @Binding var showSignIn:Bool
    @State private var username: String = ""
    @State private var showUsernameScreen = false
    @State private var errorMessage: String?
    @State private var isLoading = false
    @EnvironmentObject var appState: AppState
    
    var body: some View {
        VStack(spacing: 45) {
            if !showUsernameScreen {
                TopView(title: "Create a new account", details:"Please fill the form to continue")
                InfoTF(title: "Email", text: $email)
                PasswordCheckField(text: $password)
                
                SignButton(title: "Sign up", action: continueToUsername)
                    .disabled(isLoading)
                
                if let errorMessage = errorMessage {
                    Text(errorMessage)
                        .foregroundColor(.red)
                        .multilineTextAlignment(.center)
                        .padding()
                }
            } 
            else {
                CreateUsernameView(email: email.trimmingCharacters(in: .whitespaces),
                                   password: password, username: $username)
                    .environmentObject(appState)
            }
            
            Spacer()
            Button {
                email = ""
                password = ""
                withAnimation {
                    showSignIn.toggle()
                }
            } label: {
                Text("Already have an account? ***Sign in***")
            }
            .tint(.primary)
        }
        .padding(.horizontal)
    }

    private func continueToUsername() {
        let trimmed = email.trimmingCharacters(in: .whitespaces)
        if trimmed.isEmpty || password.isEmpty {
            errorMessage = "Email and Password are required."
            return
        }
        guard trimmed.range(of: #"^[^\s@]+@[^\s@]+\.[^\s@]+$"#, options: .regularExpression) != nil else {
            errorMessage = "Please enter a valid email address."
            return
        }
        guard PasswordRules.isValid(password) else {
            errorMessage = PasswordRules.message
            return
        }
        isLoading = true
        Task { @MainActor in
            defer { isLoading = false }
            do {
                if try await NetworkManager.shared.isEmailAvailable(trimmed) {
                    errorMessage = nil
                    showUsernameScreen = true
                } else {
                    errorMessage = "This email is already registered. Please use a different email."
                }
            } catch {
                errorMessage = error.localizedDescription
            }
        }
    }
}


#Preview{
    HomeView()
        .environmentObject(AppState())
}

