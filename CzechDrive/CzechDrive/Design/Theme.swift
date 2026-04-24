import SwiftUI

// MARK: - Theme Model (RisoTheme port)
// Matches redwood-clean-writer's theme object exactly
struct AppTheme {
    let background: Color
    let text: Color
    let accent: Color
    let cursor: Color
    let selection: Color
    let strikethrough: Color
}

extension AppTheme {
    static let defaultTheme = AppTheme(
        background: Palette.bg,
        text: Palette.text,
        accent: Palette.accent,
        cursor: Palette.accent,
        selection: Palette.selection,
        strikethrough: Palette.strikethrough
    )

    static func themed(accent: Color) -> AppTheme {
        AppTheme(
            background: Palette.bg,
            text: Palette.text,
            accent: accent,
            cursor: accent,
            selection: accent.opacity(0.2),
            strikethrough: accent
        )
    }
}

// MARK: - Environment Key
private struct ThemeKey: EnvironmentKey {
    static let defaultValue = AppTheme.defaultTheme
}

extension EnvironmentValues {
    var appTheme: AppTheme {
        get { self[ThemeKey.self] }
        set { self[ThemeKey.self] = newValue }
    }
}

// MARK: - View Modifier
struct ThemeModifier: ViewModifier {
    let theme: AppTheme
    
    func body(content: Content) -> some View {
        content.environment(\.appTheme, theme)
    }
}

extension View {
    func appTheme(_ theme: AppTheme) -> some View {
        modifier(ThemeModifier(theme: theme))
    }
}
