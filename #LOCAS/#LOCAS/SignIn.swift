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
    @State var isSignedIn = false
    var action:() -> Void
    var body: some View{
        if AppState().isSignedIn {
            SignInWelcomeView()
                .environmentObject(appState)
        }
        else {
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
                
                SignButton(title: "Sign in", action: {
                    NetworkManager.shared.login(emailOrUsername: emailOrUsername, password: password) { result in
                        DispatchQueue.main.async {
                            switch result {
                            case .success(let token):
                                appState.isSignedIn = true
                                                
                                print("Login successful, token: \(token)")
                            case .failure(let error):
                                self.errorMessage = error.localizedDescription
                                print("Login failed: \(error.localizedDescription)")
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
                OrView(title: "or")
                HStack(spacing:65){
                    signAccount(image: "applelogo", width:32, height: 32, action:{})
                    signAccount(image: "envelope", width:32, height: 32, action:{})
                    signAccount(image: "globe", width:32, height: 32, action:{})
                    
                    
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
        }
    }
}

#Preview {
    HomeView()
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
                .foregroundStyle(isActive ? .white : .secondary)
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
        Button(action: {}, label: {
            Image(systemName: image).renderingMode(.template)
                .resizable().scaledToFill()
                .frame(width: width, height: height)
        })
        .tint(.primary)
    }
}


