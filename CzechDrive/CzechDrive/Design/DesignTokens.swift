import SwiftUI

// MARK: - Golden Ratio Spacing System
// Ported from redwood-clean-writer CSS custom properties
// --space-xs: 8, --space-sm: 13, --space-md: 21, --space-lg: 34, --space-xl: 55, --space-xxl: 89
enum Space {
    static let xs: CGFloat = 8
    static let sm: CGFloat = 13
    static let md: CGFloat = 21
    static let lg: CGFloat = 34
    static let xl: CGFloat = 55
    static let xxl: CGFloat = 89
    static let touchMin: CGFloat = 44
}

// MARK: - Typography Scale
// Ported from redwood-clean-writer: Space Mono, 11px uppercase labels, 13px content
enum Typography {
    static let label = Font.custom("PingFang SC", size: 11, relativeTo: .caption).weight(.medium)
    static let caption = Font.custom("PingFang SC", size: 12, relativeTo: .caption)
    static let bodySmall = Font.custom("PingFang SC", size: 15, relativeTo: .body)
    static let body = Font.custom("PingFang SC", size: 17, relativeTo: .body)
    static let title = Font.custom("Songti SC", size: 22, relativeTo: .title3).weight(.semibold)
    static let hero = Font.custom("Songti SC", size: 36, relativeTo: .largeTitle).weight(.semibold)
    static let stat = Font.custom("Songti SC", size: 28, relativeTo: .title2).weight(.medium)
    
    static let trackingLabel: CGFloat = 0.04 * 11
    static let trackingTitle: CGFloat = 1.4
}

// MARK: - Colors (Redwood Clean Writer Palette)
// --bg-color: #FDFBF7, --text-color: #333333, --accent-color: #F15060
enum Palette {
    static let bg = Color(hex: "FDFBF7")
    static let text = Color(hex: "333333")
    static let accent = Color(hex: "F15060")
    static let selection = Color(hex: "F15060").opacity(0.2)
    static let strikethrough = Color(hex: "F15060")
    
    // Opacity variants matching CSS patterns: ${theme.text}15, ${theme.text}10, etc.
    static func text(_ opacity: Double) -> Color { text.opacity(opacity) }
    static func accent(_ opacity: Double) -> Color { accent.opacity(opacity) }
    static func bg(_ opacity: Double) -> Color { bg.opacity(opacity) }
}

// MARK: - Corner Radius
enum Radius {
    static let sm: CGFloat = 4
    static let md: CGFloat = 10 // iOS system card radius
    static let lg: CGFloat = 12
}

// MARK: - Border Styles
enum Border {
    static func hairline(color: Color = Palette.text(0.15)) -> some View {
        Rectangle().fill(color).frame(height: 1)
    }
    
    static func dashed(color: Color = Palette.accent(0.4)) -> some View {
        Rectangle()
            .stroke(style: StrokeStyle(lineWidth: 1, dash: [4, 4]))
            .foregroundStyle(color)
    }
}

// MARK: - Color Hex Extension
extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3:
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6:
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8:
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (255, 0, 0, 0)
        }
        self.init(.sRGB, red: Double(r) / 255, green: Double(g) / 255, blue: Double(b) / 255, opacity: Double(a) / 255)
    }
}
