import SwiftUI
import SwiftData

struct QuizView: View {
    let moduleId: String?
    let chapterId: String?
    let mode: QuizMode

    @Environment(\.appTheme) private var theme
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Environment(AppSettings.self) private var settings

    @State private var engine: QuizEngine?
    @State private var translator = Translator()

    var body: some View {
        NavigationStack {
            ZStack {
                theme.background.ignoresSafeArea()
                GrainBackground().opacity(0.8)

                if let engine {
                    if engine.mode == .swipe, let question = engine.currentQuestion {
                        SwipeQuizContent(engine: engine, question: question, translator: translator)
                    } else if let question = engine.currentQuestion {
                        QuizContentRedwood(engine: engine, question: question, translator: translator)
                            .correctFlash(trigger: engine.showExplanation && engine.isCorrect)
                            .incorrectFlash(trigger: engine.showExplanation && !engine.isCorrect)
                    } else if engine.isFinished {
                        ResultViewRedwood(session: engine.session) {
                            dismiss()
                        }
                    } else {
                        ProgressView()
                            .tint(theme.accent)
                    }
                } else {
                    ProgressView()
                        .tint(theme.accent)
                }
            }
            .navigationTitle(navigationTitle)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Done") { dismiss() }
                        .foregroundStyle(theme.accent)
                }

                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        settings.studyLanguage = settings.studyLanguage.next
                    } label: {
                        Text(settings.studyLanguage.shortLabel)
                            .font(Typography.caption)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 6)
                            .background(.ultraThinMaterial, in: Capsule())
                            .foregroundStyle(theme.accent)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .task {
            guard engine == nil else { return }
            let newEngine = QuizEngine(context: context)
            await newEngine.loadQuestions(moduleId: moduleId, chapterId: chapterId, mode: mode)
            engine = newEngine
        }
    }

    private var navigationTitle: String {
        guard let engine else { return "Loading" }
        let total = engine.session?.totalQuestions ?? 0
        return engine.mode == .swipe ? "Swipe \(engine.currentIndex + 1)/\(total)" : "Q\(engine.currentIndex + 1)/\(total)"
    }
}

struct QuizContentRedwood: View {
    @Environment(\.appTheme) private var theme
    @Environment(AppSettings.self) private var settings

    let engine: QuizEngine
    let question: Question
    let translator: Translator

    var body: some View {
        ScrollView {
            VStack(spacing: Space.md) {
                ProgressRippleShader(progress: engine.progress)
                    .frame(height: 5)
                    .clipShape(.capsule)

                RWCard {
                    VStack(alignment: .leading, spacing: Space.sm) {
                        HStack {
                            Text(question.chapterId)
                                .font(Typography.label)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 5)
                                .background(theme.accent.opacity(0.1), in: Capsule())
                                .foregroundStyle(theme.accent)

                            Spacer()

                            Text(modeBadge)
                                .font(Typography.caption)
                                .foregroundStyle(theme.text.opacity(0.5))
                        }

                        localizedBlock(for: question.text)
                    }
                }

                VStack(spacing: Space.xs) {
                    ForEach(question.options.indices, id: \.self) { index in
                        OptionButtonRedwood(
                            index: index,
                            text: question.options[index],
                            secondaryText: secondaryText(for: question.options[index]),
                            isSelected: engine.selectedOption == index,
                            isCorrect: index == question.correctIndex,
                            showResult: engine.showExplanation
                        ) {
                            withAnimation(.spring(response: 0.2, dampingFraction: 0.88)) {
                                engine.selectOption(index)
                            }
                        }
                    }
                }

                if engine.showExplanation {
                    RWCard {
                        VStack(alignment: .leading, spacing: Space.sm) {
                            HStack {
                                Image(systemName: engine.isCorrect ? "checkmark.circle.fill" : "xmark.circle.fill")
                                    .foregroundStyle(engine.isCorrect ? .green : .red)
                                Text(engine.isCorrect ? "Correct" : "Review again")
                                    .font(Typography.body)
                                    .foregroundStyle(engine.isCorrect ? .green : .red)
                                Spacer()
                            }

                            localizedBlock(for: question.explanation)

                            Button {
                                withAnimation(.spring(response: 0.25, dampingFraction: 0.9)) {
                                    engine.next()
                                }
                            } label: {
                                HStack {
                                    Text("Continue")
                                        .font(Typography.body)
                                    Spacer()
                                    Image(systemName: "arrow.right")
                                }
                                .padding(.horizontal, Space.sm)
                                .padding(.vertical, 14)
                                .background(theme.accent, in: RoundedRectangle(cornerRadius: Radius.md))
                                .foregroundStyle(Palette.bg)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                }
            }
            .padding(.horizontal, Space.sm)
            .padding(.vertical, Space.sm)
        }
    }

    private var modeBadge: String {
        switch settings.studyLanguage {
        case .czech: return "CZ only"
        case .chinese: return "中文 only"
        case .bilingual: return "CZ + 中文"
        }
    }

    @ViewBuilder
    private func localizedBlock(for text: String) -> some View {
        switch settings.studyLanguage {
        case .czech:
            Text(text)
                .font(Typography.body)
                .lineSpacing(6)
                .foregroundStyle(theme.text)

        case .chinese:
            Text(translator.translate(text, to: settings.studyLanguage.translationTarget))
                .font(Typography.body)
                .lineSpacing(6)
                .foregroundStyle(theme.text)

        case .bilingual:
            VStack(alignment: .leading, spacing: 10) {
                Text(text)
                    .font(Typography.body)
                    .lineSpacing(5)
                    .foregroundStyle(theme.text)
                Text(translator.translate(text, to: settings.studyLanguage.translationTarget))
                    .font(Typography.bodySmall)
                    .lineSpacing(5)
                    .foregroundStyle(theme.text.opacity(0.58))
            }
        }
    }

    private func secondaryText(for text: String) -> String? {
        settings.studyLanguage == .bilingual ? translator.translate(text, to: settings.studyLanguage.translationTarget) : nil
    }
}

private struct SwipeQuizContent: View {
    @Environment(\.appTheme) private var theme
    @Environment(AppSettings.self) private var settings

    let engine: QuizEngine
    let question: Question
    let translator: Translator

    @State private var isRevealed = false
    @State private var dragOffset: CGSize = .zero

    var body: some View {
        GeometryReader { proxy in
            VStack(spacing: Space.md) {
                RWCard {
                    VStack(alignment: .leading, spacing: 6) {
                        RWLabel(text: "Tinder Mode", color: theme.accent)
                        Text("Tap to reveal the answer. Swipe right if you knew it, left if you want it again.")
                            .font(Typography.bodySmall)
                            .foregroundStyle(theme.text.opacity(0.7))
                    }
                }
                .padding(.horizontal, Space.sm)

                Spacer(minLength: 0)

                swipeCard(in: proxy.size)
                    .frame(maxWidth: .infinity)
                    .padding(.horizontal, Space.sm)

                if isRevealed {
                    HStack(spacing: Space.sm) {
                        swipeAction(title: "Again", icon: "arrow.uturn.left", color: .red) {
                            submitSwipe(knewIt: false)
                        }

                        swipeAction(title: "Knew It", icon: "heart.fill", color: theme.accent) {
                            submitSwipe(knewIt: true)
                        }
                    }
                    .padding(.horizontal, Space.sm)
                }

                Spacer(minLength: Space.sm)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .padding(.vertical, Space.sm)
        }
    }

    private func swipeCard(in size: CGSize) -> some View {
        let progress = min(abs(dragOffset.width) / 140, 1)

        return VStack(alignment: .leading, spacing: Space.md) {
            HStack {
                Text(question.chapterId)
                    .font(Typography.label)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 5)
                    .background(theme.accent.opacity(0.1), in: Capsule())
                    .foregroundStyle(theme.accent)

                Spacer()

                Text(isRevealed ? "Swipe to rate" : "Tap to reveal")
                    .font(Typography.caption)
                    .foregroundStyle(theme.text.opacity(0.5))
            }

            localizedCardText(question.text, primary: true)

            Spacer(minLength: 0)

            if isRevealed {
                RWCard {
                    VStack(alignment: .leading, spacing: 8) {
                        RWLabel(text: "Correct Answer", color: theme.accent)
                        localizedCardText(question.options[question.correctIndex], primary: false)
                        localizedCardText(question.explanation, primary: false)
                    }
                }
            } else {
                Text("One tap reveals the correct answer, then the next gesture keeps the loop moving.")
                    .font(Typography.bodySmall)
                    .foregroundStyle(theme.text.opacity(0.52))
            }
        }
        .padding(Space.md)
        .frame(maxWidth: .infinity, minHeight: min(size.height * 0.62, 520))
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 28))
        .overlay(
            RoundedRectangle(cornerRadius: 28)
                .stroke(theme.accent.opacity(0.14 + 0.25 * progress), lineWidth: 1)
        )
        .rotationEffect(.degrees(Double(dragOffset.width / 18)))
        .offset(dragOffset)
        .shadow(color: theme.text.opacity(0.08), radius: 18, x: 0, y: 10)
        .gesture(
            DragGesture()
                .onChanged { value in
                    guard isRevealed else { return }
                    dragOffset = value.translation
                }
                .onEnded { value in
                    guard isRevealed else { return }
                    if value.translation.width > 120 {
                        submitSwipe(knewIt: true)
                    } else if value.translation.width < -120 {
                        submitSwipe(knewIt: false)
                    } else {
                        withAnimation(.spring(response: 0.28, dampingFraction: 0.86)) {
                            dragOffset = .zero
                        }
                    }
                }
        )
        .onTapGesture {
            guard !isRevealed else { return }
            withAnimation(.spring(response: 0.32, dampingFraction: 0.88)) {
                isRevealed = true
            }
        }
        .overlay(alignment: .topLeading) {
            if isRevealed && dragOffset.width < 0 {
                swipeStamp(title: "AGAIN", color: .red)
                    .padding(Space.md)
                    .opacity(min(abs(dragOffset.width) / 110, 1))
            }
        }
        .overlay(alignment: .topTrailing) {
            if isRevealed && dragOffset.width > 0 {
                swipeStamp(title: "KNEW IT", color: theme.accent)
                    .padding(Space.md)
                    .opacity(min(abs(dragOffset.width) / 110, 1))
            }
        }
    }

    private func swipeAction(title: String, icon: String, color: Color, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack {
                Image(systemName: icon)
                Text(title)
                    .font(Typography.body)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .background(color.opacity(0.1), in: RoundedRectangle(cornerRadius: Radius.md))
            .foregroundStyle(color)
            .overlay(
                RoundedRectangle(cornerRadius: Radius.md)
                    .stroke(color.opacity(0.22), lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
    }

    private func swipeStamp(title: String, color: Color) -> some View {
        Text(title)
            .font(Typography.label)
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(color.opacity(0.1), in: Capsule())
            .foregroundStyle(color)
            .overlay(
                Capsule()
                    .stroke(color.opacity(0.35), lineWidth: 1)
            )
    }

    @ViewBuilder
    private func localizedCardText(_ text: String, primary: Bool) -> some View {
        switch settings.studyLanguage {
        case .czech:
            Text(text)
                .font(primary ? Typography.title : Typography.body)
                .foregroundStyle(theme.text)
                .lineSpacing(6)

        case .chinese:
            Text(translator.translate(text, to: settings.studyLanguage.translationTarget))
                .font(primary ? Typography.title : Typography.body)
                .foregroundStyle(theme.text)
                .lineSpacing(6)

        case .bilingual:
            VStack(alignment: .leading, spacing: 10) {
                Text(text)
                    .font(primary ? Typography.title : Typography.body)
                    .foregroundStyle(theme.text)
                    .lineSpacing(5)
                Text(translator.translate(text, to: settings.studyLanguage.translationTarget))
                    .font(Typography.bodySmall)
                    .foregroundStyle(theme.text.opacity(0.58))
                    .lineSpacing(5)
            }
        }
    }

    private func submitSwipe(knewIt: Bool) {
        withAnimation(.spring(response: 0.28, dampingFraction: 0.85)) {
            dragOffset = CGSize(width: knewIt ? 440 : -440, height: 0)
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.12) {
            engine.registerSwipeResult(knewIt: knewIt)
            dragOffset = .zero
            isRevealed = false
        }
    }
}

struct OptionButtonRedwood: View {
    @Environment(\.appTheme) private var theme
    let index: Int
    let text: String
    let secondaryText: String?
    let isSelected: Bool
    let isCorrect: Bool
    let showResult: Bool
    let action: () -> Void

    private var backgroundColor: Color {
        if showResult {
            if isCorrect { return Color.green.opacity(0.12) }
            if isSelected && !isCorrect { return Color.red.opacity(0.12) }
        }
        if isSelected { return theme.accent.opacity(0.12) }
        return theme.text.opacity(0.03)
    }

    private var foregroundColor: Color {
        if showResult {
            if isCorrect { return .green }
            if isSelected && !isCorrect { return .red }
        }
        if isSelected { return theme.accent }
        return theme.text
    }

    private var icon: String? {
        if showResult {
            if isCorrect { return "checkmark.circle.fill" }
            if isSelected && !isCorrect { return "xmark.circle.fill" }
        }
        if isSelected { return "checkmark.circle.fill" }
        return nil
    }

    var body: some View {
        Button(action: action) {
            HStack(spacing: Space.sm) {
                Text(optionBadge)
                    .font(Typography.bodySmall)
                    .frame(width: 30, height: 30)
                    .background(foregroundColor.opacity(0.12), in: Circle())
                    .foregroundStyle(foregroundColor)

                VStack(alignment: .leading, spacing: secondaryText == nil ? 0 : 4) {
                    Text(text)
                        .font(Typography.body)
                        .foregroundStyle(theme.text)
                        .multilineTextAlignment(.leading)

                    if let secondaryText {
                        Text(secondaryText)
                            .font(Typography.bodySmall)
                            .foregroundStyle(theme.text.opacity(0.55))
                            .multilineTextAlignment(.leading)
                    }
                }

                Spacer()

                if let icon {
                    Image(systemName: icon)
                        .foregroundStyle(foregroundColor)
                }
            }
            .padding(.horizontal, Space.sm)
            .padding(.vertical, 14)
            .background(backgroundColor, in: RoundedRectangle(cornerRadius: Radius.md))
            .overlay(
                RoundedRectangle(cornerRadius: Radius.md)
                    .stroke(
                        showResult && isCorrect ? Color.green.opacity(0.3) :
                        showResult && isSelected && !isCorrect ? Color.red.opacity(0.3) :
                        isSelected ? theme.accent.opacity(0.3) : theme.text.opacity(0.08),
                        lineWidth: 1
                    )
            )
        }
        .buttonStyle(.plain)
        .disabled(showResult)
        .pulseFeedback(active: isSelected && !showResult)
    }

    private var optionBadge: String {
        String(Character(UnicodeScalar(65 + index)!))
    }
}
