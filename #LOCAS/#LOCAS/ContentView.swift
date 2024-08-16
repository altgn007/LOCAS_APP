import SwiftUI

struct LineSegment: Shape {
    var lengthFactor: CGFloat
    
    func path(in rect: CGRect) -> Path {
        let start = CGPoint(x: rect.midX, y: rect.height)
        let end = CGPoint(x: rect.midX, y: rect.height - rect.height * lengthFactor)

        var path = Path()
        path.move(to: start)
        path.addLine(to: end)
        return path
    }
}


struct ContentView: View {
    @EnvironmentObject var appState: AppState

    @State private var showHomeView = false
    @State private var scaleFactors: [CGFloat] = Array(repeating:1.0, count: 50)
    let numberOfLines = 50
    
    var body: some View {
        if showHomeView {
            HomeView()
                .environmentObject(appState)
                .transition(.move(edge: .trailing))
        }
        else {
            
            GeometryReader { geometry in
                VStack(alignment: .leading, spacing: 20) {
                    Text("Discover and Share Your Favorite Cafes")
                        .font(.system(size: 45))
                        .fontWeight(.bold)
                        .padding(.top, 20)
                        .padding(.horizontal, 30)
                    
                    Text("Create, connect, and capture moments at the most aesthetic cafes. Enjoy finding and sharing hidden gems with friends")
                        .font(.system(size: 18))
                        .lineSpacing(8)
                        .padding(.horizontal, 30)
                    
                    Spacer()
                    
                    HStack(spacing: 0) {
                        Spacer().frame(width: 30)
                        
                        Button(action: {
                            withAnimation {
                                showHomeView .toggle()
                            }
                            
                        }) {
                            HStack {
                                Text("Get Started")
                                    .fontWeight(.bold)
                                    .padding(.leading, 25)
                                Spacer()
                                Image(systemName: "arrow.right").padding(.trailing, 25)
                            }
                            .frame(width: geometry.size.width - 30, height: 50)
                            .background(Color.primary)
                            .foregroundColor(.white)
                            .cornerRadius(1)
                            
                        }
                    }
                    
                    
                    Spacer().frame(height: 100)
                    
                    HStack(spacing: 5) {
                        
                        ForEach(0..<numberOfLines, id: \.self) { index in
                            LineSegment(lengthFactor: scaleFactors[index])
                                .stroke(Color.primary, lineWidth: 5.0)
                                .frame(height: geometry.size.height * 0.43)
                                .scaleEffect(x: 1.0, y: scaleFactors[index], anchor: .bottom)
                                .animation(Animation.easeInOut(duration: Double.random(in: 1.0...4.0)).repeatForever(autoreverses: true), value: scaleFactors[index])
                                .onAppear {
                                    animateLine(index: index)
                                }
                        }
                    }
                    .frame(maxWidth: .infinity, maxHeight: geometry.size.height * 0.33, alignment: .bottom)
                    .padding(.bottom, 0)
                    
                    
                    
                }
                .frame(width: geometry.size.width, height: geometry.size.height, alignment: .top)
            }.cornerRadius(1)
                .edgesIgnoringSafeArea(.bottom)
                .background(Color.white)
        }
        
    }
    func animateLine(index: Int) {
        let baseDuration: Double = 2.0
        let randomFactor = Double.random(in: 0.5...1.5)
        let animationDuration = baseDuration * randomFactor
        
        withAnimation(Animation.easeInOut(duration: animationDuration).repeatForever(autoreverses: true)) {
            scaleFactors[index] = CGFloat.random(in: 0.33...1.0)
        }
        
    }
}

#Preview {
    ContentView()
}



    
