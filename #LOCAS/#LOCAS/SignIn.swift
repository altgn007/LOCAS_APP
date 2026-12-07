import SwiftUI

struct SignIn: View{
    @EnvironmentObject var appState: AppState
    @FocusState var isActive
    @Binding var emailOrUsername:String
    @Binding var password:String
    @Binding var Remember: Bool
    @Binding var showSignUp:Bool
    @State private var errorMessage: String?
    @State var showForgotView = false
    @State private var isLoading = false
    @State private var showComingSoon = false
    var body: some View{
        VStack(spacing: 45){
            TopView(title: "Welcome back", details:"Please sign in to your account")
            InfoTF(title: "Username or Email", text: $emailOrUsername)
            VStack(spacing: 24){
                PasswordTF(title: "Password", text: $password)
                
                HStack{
                    Toggle(isOn: $Remember, label: {
                        Text("Label")
                    })
                    .toggleStyle(RememberStyle())
                    Spacer()
                    Button(action: {
                        showForgotView.toggle()
                    }, label: {
                        Text("Forget password?").bold()
                            .font(.footnote)
                    })
                    .tint(.primary)
                }
            }
            
            SignButton(title: "Sign in", action: signIn)
                .disabled(isLoading)
                
            if let errorMessage = errorMessage {
                Text(errorMessage)
                    .foregroundColor(.red)
                    .multilineTextAlignment(.center)
                    .padding()
            }
            OrView(title: "or")
            HStack(spacing:65){
                signAccount(image: "applelogo", width:32, height: 32, action:{ showComingSoon = true })
                signAccount(image: "envelope", width:32, height: 32, action:{ showComingSoon = true })
                signAccount(image: "globe", width:32, height: 32, action:{ showComingSoon = true })
                
                
            }
            Spacer()
            Button {
                emailOrUsername = ""
                password = ""
                withAnimation{
                    showSignUp .toggle()
                }
            } label: {
                Text("Don't have an account? ***Sign up***")
            }
            .tint(.primary)
        }
        .padding()
        .sheet(isPresented: $showForgotView, content: {
            ForgotView()
                .presentationDetents([.fraction(0.4)])
        })
        .alert("Coming soon", isPresented: $showComingSoon) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("Social sign-in is not available yet. Please use your username or email.")
        }
    }

    private func signIn() {
        let login = emailOrUsername.trimmingCharacters(in: .whitespaces)
        guard !login.isEmpty, !password.isEmpty else {
            errorMessage = "Please enter your username or email and password."
            return
        }
        isLoading = true
        Task { @MainActor in
            defer { isLoading = false }
            do {
                let auth = try await NetworkManager.shared.login(emailOrUsername: login, password: password)
                errorMessage = nil
                appState.signIn(with: auth, remember: Remember, welcome: true)
            } catch {
                errorMessage = error.localizedDescription
            }
        }
    }
}

#Preview {
    HomeView()
        .environmentObject(AppState())
}

struct TopView: View{
    var title:String
    var details:String
    var body: some View{
        VStack(alignment:.leading, spacing: 16){
            Text(title).font(.title.bold())
            Text(details)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
struct InfoTF: View{
    var title:String
    @Binding var text:String
    @FocusState var isActive
    var body: some View{
        ZStack(alignment:.leading){
            TextField("", text: $text)
                .padding(.leading)
                .frame(maxWidth: .infinity)
                .frame(height: 55).focused($isActive)
                .background(.gray.opacity(0.3), in:
                        .rect(cornerRadius: 1))
                .autocapitalization(.none)
            
            Text(title).padding(.leading)
                .offset(y: (isActive || !text.isEmpty) ? -50 : 0)
                .animation(.spring, value: isActive)
                .foregroundStyle(isActive ? .primary : .secondary)
                .onTapGesture {
                    isActive = true
                }
        }
    }
}

struct RememberStyle:ToggleStyle{
    func makeBody(configuration: Configuration)-> some View{
        Button{
            configuration.isOn.toggle()
        } label: {
            HStack{
                Image(systemName: configuration.isOn ? "checkmark.square" :"square")
                    .contentTransition(.symbolEffect)
                Text("Remember")
            }
        }
        .tint(.primary)
    }
}

struct SignButton: View {
    var title:String
    var action:() -> Void
    var body: some View{
        Button(action: {action()}, label: {
            Text(title).foregroundStyle(.white).font(.title2.bold())
                .frame(maxWidth: .infinity)
                .frame(height: 55)
                .background(.primary, in: .rect(cornerRadius: 1))
        })
        .tint(.primary)
    }
}
struct OrView: View {
    var title:String
    var body: some View {
        HStack{
            Rectangle()
                .frame(height: 1.5)
                .foregroundStyle(.gray.opacity(0.3))
        Text(title)
            Rectangle()
                .frame(height: 1.5)
                .foregroundStyle(.gray.opacity(0.3))
        }
    }
}

struct signAccount: View{
    var image:String
    var width:CGFloat
    var height:CGFloat
    var action:() -> Void
    var body: some View {
        Button(action: action, label: {
            Image(systemName: image).renderingMode(.template)
                .resizable().scaledToFill()
                .frame(width: width, height: height)
        })
        .tint(.primary)
    }
}


