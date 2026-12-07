import SwiftUI

struct CreateUsernameView: View {
    @State var email: String
    @State var password: String
    @Binding  var username: String
    @State private var errorMessage: String?
    @State private var isLoading = false
    @EnvironmentObject var appState: AppState
    
    var body: some View {
        VStack(spacing: 28) {
            VStack(spacing: 8) {
                Text("Create a username")
                    .font(.title.bold())
                Text("Create a new username for your account\nThe username must be at least 3 characters")
                    .fixedSize(horizontal: false, vertical: true)
                    .foregroundStyle(.secondary)
            }
            .multilineTextAlignment(.center)
            
            TextField("Username", text: $username)
                .padding(.leading)
                .frame(maxWidth: .infinity)
                .frame(height: 55)
                .background(.gray.opacity(0.3), in: .rect(cornerRadius: 1))
                .autocapitalization(.none)
                .disableAutocorrection(true)
            
            if let errorMessage = errorMessage {
                Text(errorMessage)
                    .foregroundColor(.red)
                    .multilineTextAlignment(.center)
                    .padding()
            }
            
            SignButton(title: "Continue", action: createAccount)
                .disabled(isLoading)
            
            Spacer()
        }
        .padding()
        .padding(.top, 20)
    }
    
    /// Same rule as the backend: 3-30 characters, letters, digits, "." or "_".
    private static let usernamePattern = #"^[a-z0-9._]{3,30}$"#

    private func createAccount() {
        let name = username.trimmingCharacters(in: .whitespaces).lowercased()
        guard name.count >= 3 else {
            errorMessage = "Username must be at least 3 characters long."
            return
        }
        guard name.range(of: Self.usernamePattern, options: .regularExpression) != nil else {
            errorMessage = "Username can only contain letters, numbers, \".\" and \"_\" (max 30)."
            return
        }
        isLoading = true
        Task { @MainActor in
            defer { isLoading = false }
            do {
                guard try await NetworkManager.shared.isUsernameAvailable(name) else {
                    errorMessage = "Username is already taken."
                    return
                }
                let auth = try await NetworkManager.shared.signup(email: email, password: password, username: name)
                errorMessage = nil
                appState.signIn(with: auth, remember: true, welcome: false)
            } catch {
                errorMessage = error.localizedDescription
            }
        }
    }
}
