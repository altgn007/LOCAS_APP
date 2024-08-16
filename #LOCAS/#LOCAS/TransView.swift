/*import SwiftUI

struct TransView: View {
    @State private var scaleFactors: [CGFloat] = Array(repeating:1.0, count: 50)
    let numberOfLines = 50
    var body: some View{
        GeometryReader { geometry in
            VStack(alignment: .leading, spacing: 20) {
                HStack(spacing: 5) {
                    ForEach(0..<numberOfLines, id: \.self) { index in
                        LineSegment2(lengthFactor: scaleFactors[index])
                            .stroke(Color.primary, lineWidth: 5.0)
                            .frame(height: geometry.size.height * 0.43)
                            .scaleEffect(x: 1.0, y: scaleFactors[index], anchor: .top)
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
            
        }
        .edgesIgnoringSafeArea(.top)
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

#Preview{
    TransView()
}

struct LineSegment2: Shape {
    var lengthFactor: CGFloat
    
    func path(in rect: CGRect) -> Path {
        let start = CGPoint(x: rect.minX, y: rect.minY - 2)
        let end = CGPoint(x: rect.midX, y: rect.maxY + (1 * rect.height) * lengthFactor)

        var path = Path()
        path.move(to: start)
        path.addLine(to: end)
        return path
    }
}
*/
