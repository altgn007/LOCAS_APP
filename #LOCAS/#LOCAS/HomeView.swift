import SwiftUI

struct HomeView: View {
    @State private var emailOrUsername=""
    @State private var email=""
    @State private var Password=""
    @State private var Remember=false
    @State private var showSignIn=true
    @EnvironmentObject var appState: AppState

    var body: some View {
        ScrollView(.vertical,showsIndicators: true){
            if showSignIn{
                SignIn(emailOrUsername: $emailOrUsername, password: $Password, Remember: $Remember, showSignUp: $showSignIn)
                .transition(.asymmetric(insertion: .move(edge:.leading), removal: .move(edge:
                            .leading)))
            } else{
                SignUP(email: $email, password: $Password, Remember: $Remember, showSignIn: $showSignIn)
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
        .environmentObject(AppState())
}
