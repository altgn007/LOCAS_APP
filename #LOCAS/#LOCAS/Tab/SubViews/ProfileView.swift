import SwiftUI

struct ProfileView: View {
    var body: some View {
        VStack{
            Text("Welcome, ")
                .font(.largeTitle)
                .padding()
            Spacer()
        }
        .background(Color.blue)
    }
}

#Preview {
    ProfileView()
}
