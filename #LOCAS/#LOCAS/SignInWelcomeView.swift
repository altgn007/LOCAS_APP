import SwiftUI


struct SignInWelcomeView: View{
    @EnvironmentObject var appState: AppState
    @State private var isActive = false
    @State private var size = 0.8
    @State private var opacity = 0.5
    
    var body: some View {
        VStack {
            if isActive {
                MainView()
            } else {
                VStack{
                    Spacer()
                    Text("Welcome back")
                        .font(.largeTitle)
                        .foregroundStyle(.black)
                        .opacity(opacity)
                        .scaleEffect(size)
                        .onAppear {
                            withAnimation(.easeIn(duration: 1.2)) {
                                self.size = 1.5
                                self.opacity = 1.0
                            }
                            DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
                                withAnimation(.easeOut(duration: 1.0)) {
                                    self.opacity = 0.0
                                }
                            }
                        }
                    
                    Spacer()
                    
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(Color.white)
                .edgesIgnoringSafeArea(.all)
                .onAppear {
                    DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
                        self.isActive = true
                    }
                }
            }
        }
    }
}

#Preview {
    SignInWelcomeView()
}
