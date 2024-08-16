import SwiftUI

struct CreateUsernameView: View {
    @State var email: String
    @State var password: String
    @Binding  var username: String
    @State private var errorMessage: String?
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
            
            SignButton(title: "Continue", action: {
                if username.count < 3 {
                    errorMessage = "Username must be at least 3 characters long."
                } else {
                    checkUsernameAvailability(username: username) { isAvailable in
                        if isAvailable {
                            createUser(email: email, password: password, username: username){
                                appState.isSignedIn = true
                            }
                            
                        } else {
                            errorMessage = "Username is already taken."
                        }
                    }
                }
            })
            
            Spacer()
        }
        .padding()
        .padding(.top, 20)
    }
    
    private func checkUsernameAvailability(username: String, completion: @escaping (Bool) -> Void) {
        NetworkManager.shared.checkUsername(username: username) { result in DispatchQueue.main.async {
                switch result {
                case .success(let isAvailable):
                    completion(isAvailable)
                case .failure(let error):
                    errorMessage = error.localizedDescription
                }
            }
        }
    }
    
    private func createUser(email: String, password: String, username: String, completion: @escaping () -> Void) {
        NetworkManager.shared.signup(email: email, password: password, username: username) { result in
            DispatchQueue.main.async {
                switch result {
                case .success(_):
                    errorMessage = nil
                    completion()
                case .failure(let error):
                    errorMessage = error.localizedDescription
                }
            }
        }
    }
}
