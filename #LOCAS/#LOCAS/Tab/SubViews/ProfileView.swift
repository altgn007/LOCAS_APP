import SwiftUI

struct ProfileView: View {
    @EnvironmentObject var appState: AppState

    var body: some View {
        VStack{
            Text("Welcome, \(appState.currentUser?.username ?? "")")
                .font(.largeTitle)
                .padding()
            Spacer()
            SignButton(title: "Sign out") {
                appState.signOut()
            }
            .padding()
        }
    }
}

#Preview {
    ProfileView()
        .environmentObject(AppState())
}
