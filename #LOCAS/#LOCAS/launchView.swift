import SwiftUI

struct launchView : View {
    @EnvironmentObject var appState: AppState
    @State var show = false
    @State var showContentView = false
    @State var hideLocasText = false
    var body: some View {
        GeometryReader { geo in
            VStack{
                ZStack{
                    if !hideLocasText {
                        Text("LOCAS").bold().font(.system(size: 70))
                            .foregroundStyle(.black)
                            .opacity(show ? 1: 0)
                            .offset(y: -100)
                            .offset(y: show ? 0 : -50)
                            .scaleEffect(show ? 1 : 1.9)
                    }
                }
                .frame(width: geo.size.width, height: geo.size.height)
                .background(
                    ZStack {
                        Color.white
                            .scaledToFill()
                                .scaleEffect(show ? 1 : 1.9)
                    }
                )
                ContentView()
                    .environmentObject(appState)
                    .frame(width: geo.size.width, height: geo.size.height)
                    .offset(y: showContentView ? -geo.size.height : 0)
            }
        }
        .ignoresSafeArea()
        .onAppear(){
            withAnimation(.smooth(duration: 2)){
                show.toggle()
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 2){
                withAnimation(.linear(duration: 1)){
                    showContentView = true
                    hideLocasText = true
                    
                }
            }
        }
    }
}

#Preview{
    launchView()
}

