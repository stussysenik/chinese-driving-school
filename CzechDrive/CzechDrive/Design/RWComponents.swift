import SwiftUI

// MARK: - RWLabel (11px uppercase, tracking, opacity)
// Ported from redwood: font-size: 11px, font-weight: 600, text-transform: uppercase, letter-spacing: 0.05em
struct RWLabel: View {
    let text: String
    var color: Color? = nil
    var opacity: Double = 0.8
    
    var body: some View {
        Text(text.uppercased())
            .font(Typography.label)
            .tracking(Typography.trackingLabel)
            .foregroundStyle(color?.opacity(opacity) ?? Palette.text(opacity))
    }
}

// MARK: - RWHairline (1px separator)
// Ported from redwood: border-top/bottom: 1px solid ${theme.text}10/15
struct RWHairline: View {
    var opacity: Double = 0.15
    var body: some View {
        Rectangle()
            .fill(Palette.text(opacity))
            .frame(height: 1)
    }
}

// MARK: - RWCard (rw-segment style)
// Ported from redwood: border-radius: 0.5rem, border: 1px solid #e5e7eb, overflow: hidden
struct RWCard<Content: View>: View {
    @Environment(\.appTheme) private var theme
    let content: Content
    
    init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }
    
    var body: some View {
        content
            .padding(Space.sm)
            .background(theme.background)
            .clipShape(.rect(cornerRadius: Radius.md))
            .overlay(
                RoundedRectangle(cornerRadius: Radius.md)
                    .stroke(Palette.text(0.15), lineWidth: 1)
            )
    }
}

// MARK: - RWButton (rw-button style)
// Ported from redwood: uppercase, 12px, padding 12px 16px, dashed border for secondary
struct RWButton: View {
    @Environment(\.appTheme) private var theme
    let title: String
    let style: Style
    let action: () -> Void
    
    enum Style {
        case primary, secondary, ghost, danger
    }
    
    var body: some View {
        Button(action: action) {
            Text(title.uppercased())
                .font(Typography.bodySmall)
                .tracking(Typography.trackingLabel)
                .frame(maxWidth: .infinity)
                .padding(.vertical, Space.xs)
                .padding(.horizontal, Space.sm)
                .background(backgroundColor)
                .foregroundStyle(foregroundColor)
                .clipShape(.rect(cornerRadius: Radius.sm))
                .overlay(
                    RoundedRectangle(cornerRadius: Radius.sm)
                        .stroke(borderColor, style: borderStyle)
                )
        }
        .buttonStyle(.plain)
    }
    
    private var backgroundColor: Color {
        switch style {
        case .primary: return theme.accent.opacity(0.1)
        case .secondary: return theme.accent.opacity(0.05)
        case .ghost: return .clear
        case .danger: return Color.red.opacity(0.1)
        }
    }
    
    private var foregroundColor: Color {
        switch style {
        case .primary: return theme.accent
        case .secondary: return theme.accent.opacity(0.8)
        case .ghost: return theme.text.opacity(0.5)
        case .danger: return .red
        }
    }
    
    private var borderColor: Color {
        switch style {
        case .primary: return theme.accent.opacity(0.4)
        case .secondary: return theme.accent.opacity(0.3)
        case .ghost: return theme.text.opacity(0.2)
        case .danger: return .red.opacity(0.4)
        }
    }
    
    private var borderStyle: StrokeStyle {
        switch style {
        case .secondary: return StrokeStyle(lineWidth: 1, dash: [4, 4])
        default: return StrokeStyle(lineWidth: 1)
        }
    }
}

// MARK: - RWIconButton (small icon buttons from ChapterSidebar)
struct RWIconButton: View {
    @Environment(\.appTheme) private var theme
    let icon: String
    let action: () -> Void
    var disabled: Bool = false
    
    var body: some View {
        Button(action: action) {
            Image(systemName: icon)
                .font(.system(size: 11))
                .frame(width: Space.touchMin, height: Space.touchMin)
                .foregroundStyle(theme.text.opacity(disabled ? 0.15 : 0.4))
        }
        .buttonStyle(.plain)
        .disabled(disabled)
    }
}

// MARK: - RWChapterRow (ChapterSidebar item port)
struct RWChapterRow: View {
    @Environment(\.appTheme) private var theme
    let title: String
    let meta: String
    let isActive: Bool
    let onSelect: () -> Void
    let onRename: ((String) -> Void)?
    let onDelete: (() -> Void)?
    let onMoveUp: (() -> Void)?
    let onMoveDown: (() -> Void)?
    let isFirst: Bool
    let isLast: Bool
    
    var body: some View {
        Button(action: onSelect) {
            VStack(alignment: .leading, spacing: 2) {
                HStack(spacing: 4) {
                    Text(title)
                        .font(Typography.bodySmall)
                        .fontWeight(isActive ? .semibold : .regular)
                        .foregroundStyle(isActive ? theme.accent : theme.text)
                        .lineLimit(1)
                    Spacer()
                }
                
                HStack {
                    Text(meta)
                        .font(Typography.caption)
                        .foregroundStyle(theme.text.opacity(0.35))
                    Spacer()
                    
                    if let onMoveUp {
                        RWIconButton(icon: "arrow.up", action: onMoveUp, disabled: isFirst)
                    }
                    if let onMoveDown {
                        RWIconButton(icon: "arrow.down", action: onMoveDown, disabled: isLast)
                    }
                    if let onDelete {
                        RWIconButton(icon: "xmark", action: onDelete)
                    }
                }
            }
            .padding(.horizontal, Space.sm)
            .padding(.vertical, 10)
            .background(isActive ? theme.accent.opacity(0.15) : .clear)
            .overlay(
                Rectangle()
                    .fill(isActive ? theme.accent : .clear)
                    .frame(width: 3),
                alignment: .leading
            )
        }
        .buttonStyle(.plain)
    }
}

// MARK: - RWSidebar (220px sidebar port)
struct RWSidebar<Header: View, Content: View, Footer: View>: View {
    @Environment(\.appTheme) private var theme
    let title: String
    let subtitle: String?
    @ViewBuilder let header: Header
    @ViewBuilder let content: Content
    @ViewBuilder let footer: Footer
    
    var body: some View {
        VStack(spacing: 0) {
            // Header
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    RWLabel(text: title, color: theme.accent)
                    if let subtitle {
                        Text(subtitle)
                            .font(Typography.caption)
                            .foregroundStyle(theme.text.opacity(0.4))
                    }
                }
                Spacer()
                header
            }
            .padding(.horizontal, Space.sm)
            .padding(.top, 12)
            .padding(.bottom, 8)
            
            RWHairline(opacity: 0.1)
            
            // Content
            ScrollView {
                content
            }
            
            // Footer
            VStack(spacing: 0) {
                RWHairline(opacity: 0.1)
                footer
                    .padding(Space.sm)
            }
        }
        .frame(width: 220)
        .background(theme.background)
        .overlay(
            Rectangle()
                .fill(Palette.text(0.15))
                .frame(width: 1),
            alignment: .trailing
        )
    }
}

// MARK: - RWEmptyState
struct RWEmptyState: View {
    @Environment(\.appTheme) private var theme
    let text: String
    
    var body: some View {
        Text(text)
            .font(Typography.bodySmall)
            .foregroundStyle(theme.text.opacity(0.3))
            .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

// MARK: - RWMoodTag (from MoodTagPicker)
struct RWMoodTag: View {
    @Environment(\.appTheme) private var theme
    let emoji: String
    let label: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 4) {
                Text(emoji)
                Text(label)
                    .font(Typography.caption)
            }
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(isSelected ? theme.accent.opacity(0.15) : theme.text.opacity(0.05))
            .foregroundStyle(isSelected ? theme.accent : theme.text.opacity(0.6))
            .clipShape(.capsule)
        }
        .buttonStyle(.plain)
    }
}
