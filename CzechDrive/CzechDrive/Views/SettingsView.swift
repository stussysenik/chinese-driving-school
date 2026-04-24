import SwiftUI

struct SettingsView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.appTheme) private var theme
    @Environment(AppSettings.self) private var settings

    var body: some View {
        NavigationStack {
            ZStack {
                theme.background.ignoresSafeArea()
                GrainBackground().opacity(0.7)

                ScrollView {
                    VStack(alignment: .leading, spacing: Space.md) {
                        settingsCard
                        accentCard
                        missionCard
                    }
                    .padding(Space.sm)
                }
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                        .foregroundStyle(theme.accent)
                }
            }
        }
    }

    private var settingsCard: some View {
        RWCard {
            VStack(alignment: .leading, spacing: Space.sm) {
                RWLabel(text: "Language Loop", color: theme.accent)
                Text("Keep the learning loop friction-free: switch instantly between Czech, Chinese, or both at once.")
                    .font(Typography.body)
                    .foregroundStyle(theme.text.opacity(0.82))

                HStack(spacing: Space.xs) {
                    ForEach(StudyLanguage.allCases) { language in
                        SettingsChip(
                            title: language.title,
                            isSelected: settings.studyLanguage == language
                        ) {
                            settings.studyLanguage = language
                        }
                    }
                }
            }
        }
    }

    private var accentCard: some View {
        RWCard {
            VStack(alignment: .leading, spacing: Space.sm) {
                RWLabel(text: "Highlight Color", color: theme.accent)
                Text("Tune the active highlight without changing the editorial structure.")
                    .font(Typography.body)
                    .foregroundStyle(theme.text.opacity(0.72))

                HStack(spacing: Space.xs) {
                    ForEach(AccentOption.allCases) { accent in
                        Button {
                            settings.accent = accent
                        } label: {
                            VStack(spacing: 6) {
                                Circle()
                                    .fill(accent.color)
                                    .frame(width: 28, height: 28)
                                Text(accent.title)
                                    .font(Typography.caption)
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, Space.xs)
                            .background {
                                if settings.accent == accent {
                                    RoundedRectangle(cornerRadius: Radius.md)
                                        .fill(.ultraThinMaterial)
                                } else {
                                    RoundedRectangle(cornerRadius: Radius.md)
                                        .fill(theme.text.opacity(0.035))
                                }
                            }
                            .overlay(
                                RoundedRectangle(cornerRadius: Radius.md)
                                    .stroke(settings.accent == accent ? accent.color.opacity(0.45) : theme.text.opacity(0.08), lineWidth: 1)
                            )
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
    }

    private var missionCard: some View {
        RWCard {
            VStack(alignment: .leading, spacing: Space.sm) {
                RWLabel(text: "Core Value", color: theme.accent)
                Text("Czech originals first. Chinese support when you need it. Minimal chrome, fast taps, and repetition that keeps you moving.")
                    .font(Typography.body)
                    .foregroundStyle(theme.text.opacity(0.82))

                Text("Swipe mode is built for the addictive loop: reveal, decide, move on.")
                    .font(Typography.bodySmall)
                    .foregroundStyle(theme.text.opacity(0.58))
            }
        }
    }
}

private struct SettingsChip: View {
    @Environment(\.appTheme) private var theme
    let title: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(Typography.bodySmall)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 10)
                .background {
                    if isSelected {
                        RoundedRectangle(cornerRadius: Radius.md)
                            .fill(.ultraThinMaterial)
                    } else {
                        RoundedRectangle(cornerRadius: Radius.md)
                            .fill(theme.text.opacity(0.035))
                    }
                }
                .foregroundStyle(isSelected ? theme.accent : theme.text.opacity(0.72))
                .overlay(
                    RoundedRectangle(cornerRadius: Radius.md)
                        .stroke(isSelected ? theme.accent.opacity(0.35) : theme.text.opacity(0.08), lineWidth: 1)
                )
        }
        .buttonStyle(.plain)
    }
}
