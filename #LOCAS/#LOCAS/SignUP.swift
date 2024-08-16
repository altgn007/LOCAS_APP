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
    @EnvironmentObject var appState: AppState
    
    var action: () -> Void
    
    var body: some View {
        VStack(spacing: 45) {
            if !showUsernameScreen {
                TopView(title: "Create a new account", details:"Please fill the form to continue")
                InfoTF(title: "Email", text: $email)
                PasswordCheckField(text: $password)
                
                SignButton(title: "Sign up", action: {
                    if email.isEmpty || password.isEmpty {
                        errorMessage = "Email and Password are required."
                    } 
                    else {
                        NetworkManager.shared.checkEmail(email: email) { result in
                            DispatchQueue.main.async {
                                switch result {
                                case .success(let isAvailable):
                                    if isAvailable {
                                        errorMessage = nil
                                        showUsernameScreen = true
                                    } else {
                                        errorMessage = "This email is already registered. Please use a different email."
                                        showUsernameScreen = false
                                    }
                                case .failure(let error):
                                    errorMessage = error.localizedDescription
                                    showUsernameScreen = false
                                }
                            }
                        }
                    }
                })
                
                if let errorMessage = errorMessage {
                    Text(errorMessage)
                        .foregroundColor(.red)
                        .multilineTextAlignment(.center)
                        .padding()
                }
            } 
            else {
                CreateUsernameView(email: email, password: password, username: $username)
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
}


#Preview{
    HomeView()
}

