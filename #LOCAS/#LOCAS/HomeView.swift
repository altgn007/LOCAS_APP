import SwiftUI

struct HomeView: View {
    @State private var emailOrUsername=""
    @State private var email=""
    @State private var Password=""
    @State private var Remember=false
    @State private var showSignIn=true
    @State private var showAlert = false
    @State private var alertMessage = ""
    @EnvironmentObject var appState: AppState

    var body: some View {
        ScrollView(.vertical,showsIndicators: true){
            if showSignIn{
                SignIn(emailOrUsername: $emailOrUsername, password: $Password, Remember: $Remember, showSignUp: $showSignIn){
                    NetworkManager.shared.login(emailOrUsername: emailOrUsername, password: Password) { result in
                        switch result {
                        case .success(let token):
                            alertMessage = "Login successful. Token: \(token)"
                            showAlert = true
                        case .failure(let error):
                            alertMessage = "Login failed: \(error.localizedDescription)"
                            showAlert = true
                        }
                    }
                    
                }
                
                .transition(.asymmetric(insertion: .move(edge:.leading), removal: .move(edge:
                            .leading)))
                .alert(isPresented: $showAlert) {
                        Alert(title: Text("Login Status"), message: Text(alertMessage), dismissButton: .default(Text("OK")))
                                }
            } else{
                SignUP(email: $email, password: $Password, Remember: $Remember, showSignIn: $showSignIn, action:{})
                    .transition(.asymmetric(insertion: .move(edge:.trailing), removal: .move(edge:
                            .trailing)))
            }
        }
        .ignoresSafeArea(.keyboard)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.white)
    }
}
#Preview {
    HomeView()
}
