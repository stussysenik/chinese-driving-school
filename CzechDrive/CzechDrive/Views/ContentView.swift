import SwiftUI
import SwiftData

struct ContentView: View {
    @Environment(\.appTheme) private var theme
    @Environment(\.modelContext) private var context
    @Environment(AppSettings.self) private var settings
    @Query(sort: \Question.id) private var questions: [Question]

    @State private var activeMode: Mode = .study
    @State private var modules: [ModuleDTO] = []
    @State private var chapters: [ChapterDTO] = []
    @State private var showingQuiz = false
    @State private var showingSettings = false
    @State private var selectedModule: String?
    @State private var selectedChapter: String?
    @State private var selectedQuizMode: QuizMode = .test

    enum Mode: String, CaseIterable {
        case study = "Study"
        case journal = "Progress"
        case reference = "Reference"
    }

    var body: some View {
        ZStack {
            theme.background.ignoresSafeArea()
            GrainBackground().opacity(0.72)

            VStack(spacing: 0) {
                appHeader
                modeToolbar
                RWHairline(opacity: 0.08)

                Group {
                    switch activeMode {
                    case .study:
                        ChaptersMode(
                            modules: modules,
                            chapters: chapters,
                            questions: questions,
                            selectedModule: $selectedModule,
                            selectedChapter: $selectedChapter,
                            selectedQuizMode: $selectedQuizMode,
                            showingQuiz: $showingQuiz
                        )
                    case .journal:
                        JournalView()
                    case .reference:
                        RomanView()
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .fullScreenCover(isPresented: $showingQuiz) {
            QuizView(moduleId: selectedModule, chapterId: selectedChapter, mode: selectedQuizMode)
        }
        .sheet(isPresented: $showingSettings) {
            SettingsView()
                .appTheme(settings.theme)
                .presentationDetents([.medium, .large])
                .presentationDragIndicator(.visible)
        }
        .sensoryFeedback(.selection, trigger: activeMode)
        .task {
            try? DataImporter.seedIfNeeded(context: context)
            loadMeta()
        }
    }

    private var appHeader: some View {
        HStack(alignment: .top, spacing: Space.sm) {
            VStack(alignment: .leading, spacing: 6) {
                Text("CzechDrive")
                    .font(Typography.hero)
                    .tracking(Typography.trackingTitle)
                    .foregroundStyle(theme.text)

                Text("Czech-original study flow with instant Chinese support and a fast repetition loop.")
                    .font(Typography.body)
                    .foregroundStyle(theme.text.opacity(0.72))
                    .fixedSize(horizontal: false, vertical: true)

                HStack(spacing: 8) {
                    headerBadge("Official-source workflow")
                    headerBadge(settings.studyLanguage.shortLabel)
                }
            }

            Spacer(minLength: 0)

            Button {
                showingSettings = true
            } label: {
                Image(systemName: "gearshape")
                    .font(.system(size: 18, weight: .medium))
                    .frame(width: 44, height: 44)
                    .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 14))
                    .overlay(
                        RoundedRectangle(cornerRadius: 14)
                            .stroke(theme.accent.opacity(0.14), lineWidth: 1)
                    )
                    .foregroundStyle(theme.accent)
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Open settings")
        }
        .padding(.horizontal, Space.sm)
        .padding(.top, Space.sm)
        .padding(.bottom, Space.xs)
    }

    private var modeToolbar: some View {
        HStack(spacing: Space.xs) {
            ForEach(Mode.allCases, id: \.self) { mode in
                let isActive = activeMode == mode
                Button {
                    withAnimation(.spring(response: 0.28, dampingFraction: 0.9)) {
                        activeMode = mode
                    }
                } label: {
                    VStack(spacing: 3) {
                        Image(systemName: iconFor(mode))
                            .font(.system(size: 15, weight: .medium))
                        Text(mode.rawValue)
                            .font(Typography.caption)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 10)
                    .background {
                        if isActive {
                            RoundedRectangle(cornerRadius: Radius.md)
                                .fill(.ultraThinMaterial)
                        } else {
                            RoundedRectangle(cornerRadius: Radius.md)
                                .fill(theme.text.opacity(0.035))
                        }
                    }
                    .foregroundStyle(isActive ? theme.accent : theme.text.opacity(0.55))
                    .overlay(
                        RoundedRectangle(cornerRadius: Radius.md)
                            .stroke(isActive ? theme.accent.opacity(0.22) : theme.text.opacity(0.08), lineWidth: 1)
                    )
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, Space.sm)
        .padding(.bottom, Space.sm)
    }

    private func headerBadge(_ label: String) -> some View {
        Text(label)
            .font(Typography.caption)
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(
                Capsule()
                    .fill(theme.text.opacity(0.05))
            )
            .foregroundStyle(theme.text.opacity(0.62))
    }

    private func iconFor(_ mode: Mode) -> String {
        switch mode {
        case .study: return "rectangle.stack.badge.play"
        case .journal: return "chart.bar.xaxis"
        case .reference: return "text.book.closed"
        }
    }

    private func loadMeta() {
        guard let url = Bundle.main.url(forResource: "questions", withExtension: "json"),
              let data = try? Data(contentsOf: url),
              let dataset = try? JSONDecoder().decode(Dataset.self, from: data) else { return }
        modules = dataset.modules
        chapters = dataset.chapters
    }
}

struct ChaptersMode: View {
    @Environment(\.appTheme) private var theme
    let modules: [ModuleDTO]
    let chapters: [ChapterDTO]
    let questions: [Question]
    @Binding var selectedModule: String?
    @Binding var selectedChapter: String?
    @Binding var selectedQuizMode: QuizMode
    @Binding var showingQuiz: Bool

    var body: some View {
        ScrollView {
            VStack(spacing: Space.md) {
                StudyMissionCard()
                quizModeSelector

                VStack(spacing: Space.sm) {
                    ForEach(modules) { module in
                        ModuleCardRedwood(
                            module: module,
                            chapters: chapters.filter { $0.module == module.id },
                            questionCount: questions.filter { $0.moduleId == module.id }.count
                        ) { chapterId in
                            selectedModule = module.id
                            selectedChapter = chapterId
                            showingQuiz = true
                        }
                    }
                }

                statsCard
            }
            .padding(.horizontal, Space.sm)
            .padding(.bottom, Space.lg)
            .frame(maxWidth: .infinity, alignment: .topLeading)
        }
    }

    private var quizModeSelector: some View {
        HStack(spacing: Space.xs) {
            ForEach([QuizMode.test, .learn, .review, .swipe], id: \.self) { mode in
                let isSelected = selectedQuizMode == mode
                Button {
                    withAnimation(.spring(response: 0.28, dampingFraction: 0.88)) {
                        selectedQuizMode = mode
                    }
                } label: {
                    VStack(spacing: 4) {
                        Image(systemName: iconFor(mode))
                            .font(.system(size: 15, weight: .medium))
                        Text(titleFor(mode))
                            .font(Typography.caption)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 11)
                    .background {
                        if isSelected {
                            RoundedRectangle(cornerRadius: Radius.md)
                                .fill(.ultraThinMaterial)
                        } else {
                            RoundedRectangle(cornerRadius: Radius.md)
                                .fill(theme.text.opacity(0.04))
                        }
                    }
                    .foregroundStyle(isSelected ? theme.accent : theme.text.opacity(0.54))
                    .overlay(
                        RoundedRectangle(cornerRadius: Radius.md)
                            .stroke(isSelected ? theme.accent.opacity(0.26) : theme.text.opacity(0.08), lineWidth: 1)
                    )
                }
                .buttonStyle(.plain)
            }
        }
    }

    private var statsCard: some View {
        RWCard {
            VStack(alignment: .leading, spacing: Space.sm) {
                RWLabel(text: "Coverage", color: theme.accent)

                HStack(spacing: Space.md) {
                    StatItemRedwood(value: "\(questions.count)", label: "Questions")
                    StatItemRedwood(value: "\(Set(questions.map(\.moduleId)).count)", label: "Modules")
                    StatItemRedwood(value: "\(Set(questions.map(\.chapterId)).count)", label: "Chapters")
                }
            }
        }
    }

    private func iconFor(_ mode: QuizMode) -> String {
        switch mode {
        case .test: return "checkmark.circle"
        case .learn: return "book"
        case .review: return "arrow.clockwise"
        case .swipe: return "hand.draw"
        }
    }

    private func titleFor(_ mode: QuizMode) -> String {
        switch mode {
        case .test: return "Test"
        case .learn: return "Learn"
        case .review: return "Review"
        case .swipe: return "Tinder"
        }
    }
}

private struct StudyMissionCard: View {
    @Environment(\.appTheme) private var theme

    var body: some View {
        RWCard {
            VStack(alignment: .leading, spacing: Space.sm) {
                RWLabel(text: "Main Learning Loop", color: theme.accent)
                Text("Tap fast. See the answer. Keep the streak alive.")
                    .font(Typography.title)
                    .foregroundStyle(theme.text)

                Text("The interaction model is built to feel friction-free: one-thumb navigation, quick result feedback, and swipe mode when you just want momentum.")
                    .font(Typography.body)
                    .foregroundStyle(theme.text.opacity(0.74))

                HStack(spacing: 10) {
                    pill("Czech-first prompts")
                    pill("Chinese support")
                    pill("Tinder mode")
                }
            }
        }
    }

    private func pill(_ title: String) -> some View {
        Text(title)
            .font(Typography.caption)
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(Capsule().fill(theme.accent.opacity(0.08)))
            .foregroundStyle(theme.accent)
    }
}

struct ModuleCardRedwood: View {
    @Environment(\.appTheme) private var theme
    let module: ModuleDTO
    let chapters: [ChapterDTO]
    let questionCount: Int
    let onSelect: (String?) -> Void
    @State private var isExpanded = false

    var body: some View {
        VStack(spacing: 0) {
            Button {
                withAnimation(.spring(response: 0.3, dampingFraction: 0.88)) {
                    isExpanded.toggle()
                }
            } label: {
                HStack(spacing: Space.sm) {
                    Text(module.id)
                        .font(Typography.body)
                        .frame(width: 38, height: 38)
                        .background(theme.accent.opacity(0.1), in: Circle())
                        .foregroundStyle(theme.accent)

                    VStack(alignment: .leading, spacing: 4) {
                        Text(module.title)
                            .font(Typography.body)
                            .fontWeight(.semibold)
                            .foregroundStyle(theme.text)
                        Text(module.desc)
                            .font(Typography.bodySmall)
                            .foregroundStyle(theme.text.opacity(0.48))
                    }

                    Spacer()

                    Text("\(questionCount)")
                        .font(Typography.caption)
                        .foregroundStyle(theme.text.opacity(0.45))

                    Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(theme.text.opacity(0.32))
                }
                .padding(Space.sm)
            }
            .buttonStyle(.plain)

            if isExpanded {
                VStack(spacing: 0) {
                    RWHairline(opacity: 0.08)
                        .padding(.leading, Space.md)

                    quickLaunchRow(title: "All questions", chapterId: nil)

                    ForEach(chapters) { chapter in
                        RWHairline(opacity: 0.08)
                            .padding(.leading, Space.md)
                        quickLaunchRow(title: chapter.title, chapterId: chapter.id)
                    }
                }
            }
        }
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: Radius.md))
        .overlay(
            RoundedRectangle(cornerRadius: Radius.md)
                .stroke(theme.text.opacity(0.08), lineWidth: 1)
        )
    }

    private func quickLaunchRow(title: String, chapterId: String?) -> some View {
        Button {
            onSelect(chapterId)
        } label: {
            HStack {
                Text(title)
                    .font(Typography.bodySmall)
                Spacer()
                Image(systemName: "play.fill")
                    .font(.system(size: 10, weight: .medium))
                    .foregroundStyle(theme.accent)
            }
            .padding(.horizontal, Space.md)
            .padding(.vertical, 12)
            .foregroundStyle(theme.text.opacity(0.74))
        }
        .buttonStyle(.plain)
    }
}

struct StatItemRedwood: View {
    let value: String
    let label: String

    var body: some View {
        VStack(spacing: 4) {
            Text(value)
                .font(Typography.stat)
                .contentTransition(.numericText())
            Text(label.uppercased())
                .font(Typography.label)
                .foregroundStyle(Palette.text(0.4))
        }
        .frame(maxWidth: .infinity)
    }
}
