import SwiftUI

// MARK: - CzechDrive App Icon
// Geometric steering wheel with 3 spokes representing the 3 modes:
// Chapters (quiz), Journal (daily), Roman (manuscript)
// Built with Redwood palette: cream bg + coral accent

struct AppIconView: View {
    let size: CGFloat
    
    var body: some View {
        ZStack {
            // Cream background
            Color(hex: "FDFBF7")
                .ignoresSafeArea()
            
            // Outer ring
            Circle()
                .stroke(Color(hex: "F15060"), lineWidth: size * 0.06)
                .frame(width: size * 0.7, height: size * 0.7)
            
            // Inner hub
            Circle()
                .fill(Color(hex: "F15060"))
                .frame(width: size * 0.14, height: size * 0.14)
            
            // 3 spokes at 0°, 120°, 240°
            ForEach(0..<3) { i in
                let angle = Double(i) * 120.0
                SpokeShape()
                    .fill(Color(hex: "F15060"))
                    .frame(width: size * 0.08, height: size * 0.3)
                    .rotationEffect(.degrees(angle))
            }
            
            // Small center dot
            Circle()
                .fill(Color(hex: "FDFBF7"))
                .frame(width: size * 0.06, height: size * 0.06)
        }
        .frame(width: size, height: size)
        .clipShape(.rect(cornerRadius: size * 0.22))
    }
}

// MARK: - Spoke Shape
struct SpokeShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let w = rect.width
        let h = rect.height
        path.move(to: CGPoint(x: w * 0.3, y: h * 0.05))
        path.addLine(to: CGPoint(x: w * 0.7, y: h * 0.05))
        path.addLine(to: CGPoint(x: w * 0.5, y: h * 0.95))
        path.closeSubpath()
        return path
    }
}

// MARK: - App Icon Preview
#Preview {
    HStack(spacing: 24) {
        AppIconView(size: 120)
            .shadow(color: Color.black.opacity(0.1), radius: 8, x: 0, y: 4)
        AppIconView(size: 80)
        AppIconView(size: 60)
        AppIconView(size: 40)
    }
    .padding()
}
