import SwiftUI
import SwiftData

struct RomanView: View {
    @Environment(\.appTheme) private var theme
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    @Environment(AppSettings.self) private var settings
    @Query(sort: \Question.id) private var questions: [Question]

    @State private var selectedPart: Int = 0
    @State private var selectedChapter: ChapterDTO?
    @State private var showTracker = true
    @State private var manuscriptMode = false
    @State private var translator = Translator()

    private let parts = ["Signs", "Priority", "Control", "Safety"]

    private var allChapters: [ChapterDTO] {
        guard let url = Bundle.main.url(forResource: "questions", withExtension: "json"),
              let data = try? Data(contentsOf: url),
              let dataset = try? JSONDecoder().decode(Dataset.self, from: data) else { return [] }
        return dataset.chapters
    }

    private var totalQuestions: Int { questions.count }
    private var studiedQuestions: Int { Set(questions.map(\.chapterId)).count }

    var body: some View {
        Group {
            if horizontalSizeClass == .compact {
                compactBody
            } else {
                regularBody
            }
        }
        .task {
            if selectedChapter == nil {
                selectedChapter = allChapters.first
            }
        }
    }

    private var compactBody: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Space.md) {
                RWCard {
                    VStack(alignment: .leading, spacing: 8) {
                        RWLabel(text: "Reference", color: theme.accent)
                        Text("Quiet, full-width reference reading designed like a mobile writing app rather than a dashboard.")
                            .font(Typography.body)
                            .foregroundStyle(theme.text.opacity(0.74))
                    }
                }

                chapterRail
                compactToolbar

                if let selectedChapter {
                    ChapterContent(chapter: selectedChapter, manuscriptMode: manuscriptMode, translator: translator)
                } else {
                    RWEmptyState(text: "Choose a chapter to start reading.")
                }

                if showTracker {
                    TrackerPanel(totalQuestions: totalQuestions, studied: studiedQuestions, partProgress: selectedPart)
                }
            }
            .padding(Space.sm)
        }
    }

    private var regularBody: some View {
        HStack(spacing: 0) {
            ManuscriptNav(
                chapters: allChapters,
                selectedPart: $selectedPart,
                selectedChapter: $selectedChapter
            )

            VStack(spacing: 0) {
                compactToolbar
                    .padding(.horizontal, Space.sm)
                    .padding(.vertical, 8)

                RWHairline(opacity: 0.08)

                if let selectedChapter {
                    ChapterContent(chapter: selectedChapter, manuscriptMode: manuscriptMode, translator: translator)
                } else {
                    RWEmptyState(text: "Choose a chapter to start reading.")
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(theme.background)

            if showTracker {
                TrackerPanel(totalQuestions: totalQuestions, studied: studiedQuestions, partProgress: selectedPart)
            }
        }
    }

    private var chapterRail: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: Space.xs) {
                ForEach(Array(allChapters.enumerated()), id: \.element.id) { index, chapter in
                    let isSelected = selectedChapter?.id == chapter.id
                    Button {
                        withAnimation(.spring(response: 0.28, dampingFraction: 0.88)) {
                            selectedChapter = chapter
                            selectedPart = index % max(parts.count, 1)
                        }
                    } label: {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(chapter.id)
                                .font(Typography.caption)
                            Text(chapter.title)
                                .font(Typography.bodySmall)
                                .lineLimit(2)
                                .multilineTextAlignment(.leading)
                        }
                        .frame(width: 170, alignment: .leading)
                        .padding(Space.sm)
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
                                .stroke(isSelected ? theme.accent.opacity(0.24) : theme.text.opacity(0.08), lineWidth: 1)
                        )
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private var compactToolbar: some View {
        HStack {
            Text(selectedChapter?.title ?? "Reference")
                .font(Typography.title)
            Spacer()

            Button {
                withAnimation(.spring(response: 0.24, dampingFraction: 0.88)) {
                    manuscriptMode.toggle()
                }
            } label: {
                Text(manuscriptMode ? "Essay" : "Guide")
                    .font(Typography.caption)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(.ultraThinMaterial, in: Capsule())
                    .foregroundStyle(manuscriptMode ? theme.accent : theme.text.opacity(0.55))
            }
            .buttonStyle(.plain)

            Button {
                withAnimation(.spring(response: 0.24, dampingFraction: 0.88)) {
                    showTracker.toggle()
                }
            } label: {
                Image(systemName: showTracker ? "chart.bar.fill" : "chart.bar")
                    .frame(width: 36, height: 36)
                    .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 12))
                    .foregroundStyle(theme.accent)
            }
            .buttonStyle(.plain)
        }
    }
}

private struct ManuscriptNav: View {
    @Environment(\.appTheme) private var theme
    let chapters: [ChapterDTO]
    @Binding var selectedPart: Int
    @Binding var selectedChapter: ChapterDTO?

    var body: some View {
        RWSidebar(
            title: "Reference",
            subtitle: "\(chapters.count) chapters",
            header: { EmptyView() },
            content: {
                VStack(spacing: 0) {
                    ForEach(Array(chapters.enumerated()), id: \.element.id) { index, chapter in
                        Button {
                            withAnimation(.spring(response: 0.28, dampingFraction: 0.88)) {
                                selectedChapter = chapter
                                selectedPart = index
                            }
                        } label: {
                            HStack {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(chapter.id)
                                        .font(Typography.caption)
                                    Text(chapter.title)
                                        .font(Typography.bodySmall)
                                        .lineLimit(2)
                                }
                                Spacer()
                            }
                            .padding(.horizontal, Space.sm)
                            .padding(.vertical, 10)
                            .background(selectedChapter?.id == chapter.id ? theme.accent.opacity(0.1) : .clear)
                            .foregroundStyle(selectedChapter?.id == chapter.id ? theme.accent : theme.text.opacity(0.72))
                        }
                        .buttonStyle(.plain)
                    }
                }
            },
            footer: {
                Text("Czech ↔ 中文")
                    .font(Typography.caption)
                    .foregroundStyle(theme.text.opacity(0.5))
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
        )
    }
}

private struct ChapterContent: View {
    @Environment(\.appTheme) private var theme
    @Environment(AppSettings.self) private var settings

    let chapter: ChapterDTO
    let manuscriptMode: Bool
    let translator: Translator

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Space.md) {
                RWCard {
                    VStack(alignment: .leading, spacing: Space.sm) {
                        Text(chapter.title)
                            .font(manuscriptMode ? Typography.hero : Typography.title)
                            .foregroundStyle(theme.text)

                        localizedBody(for: chapter.title)

                        Text("Use this pane as your quiet reference layer before jumping back into the fast answer loop.")
                            .font(Typography.body)
                            .foregroundStyle(theme.text.opacity(0.75))
                            .lineSpacing(6)
                    }
                }

                RWCard {
                    VStack(alignment: .leading, spacing: Space.sm) {
                        RWLabel(text: "What To Focus On", color: theme.accent)
                        Text("Read the original Czech phrasing carefully, then switch to Chinese only when you need clarity. This keeps recognition sharp for the real exam.")
                            .font(manuscriptMode ? Typography.body : Typography.bodySmall)
                            .foregroundStyle(theme.text.opacity(0.82))
                            .lineSpacing(manuscriptMode ? 8 : 6)
                    }
                }
            }
            .padding(Space.sm)
            .frame(maxWidth: manuscriptMode ? 720 : .infinity, alignment: .leading)
        }
    }

    @ViewBuilder
    private func localizedBody(for text: String) -> some View {
        switch settings.studyLanguage {
        case .czech:
            Text(text)
                .font(Typography.body)
                .foregroundStyle(theme.text.opacity(0.72))

        case .chinese:
            Text(translator.translate(text, to: settings.studyLanguage.translationTarget))
                .font(Typography.body)
                .foregroundStyle(theme.text.opacity(0.72))

        case .bilingual:
            VStack(alignment: .leading, spacing: 8) {
                Text(text)
                    .font(Typography.body)
                    .foregroundStyle(theme.text.opacity(0.8))
                Text(translator.translate(text, to: settings.studyLanguage.translationTarget))
                    .font(Typography.bodySmall)
                    .foregroundStyle(theme.text.opacity(0.56))
            }
        }
    }
}

struct TrackerPanel: View {
    @Environment(\.appTheme) private var theme
    let totalQuestions: Int
    let studied: Int
    let partProgress: Int

    var body: some View {
        RWCard {
            VStack(alignment: .leading, spacing: Space.sm) {
                RWLabel(text: "Progress", color: theme.accent)

                HStack(alignment: .lastTextBaseline, spacing: 4) {
                    Text("\(studied)")
                        .font(Typography.stat)
                    Text("/ \(totalQuestions)")
                        .font(Typography.bodySmall)
                        .foregroundStyle(theme.text.opacity(0.45))
                }

                ProgressView(value: Double(studied), total: Double(max(totalQuestions, 1)))
                    .tint(theme.accent)

                HStack {
                    ForEach(0..<5, id: \.self) { index in
                        RoundedRectangle(cornerRadius: 99)
                            .fill(index <= partProgress ? theme.accent : theme.text.opacity(0.1))
                            .frame(height: 6)
                    }
                }
            }
        }
        .padding(.horizontal, horizontalPadding)
    }

    private var horizontalPadding: CGFloat {
        UIDevice.current.userInterfaceIdiom == .pad ? Space.sm : 0
    }
}
