import SwiftUI

struct ResultViewRedwood: View {
    @Environment(\.appTheme) private var theme
    let session: QuizSession?
    let onDone: () -> Void
    
    var body: some View {
        ScrollView {
            VStack(spacing: Space.lg) {
                VStack(spacing: Space.sm) {
                    RWLabel(text: "Test Complete", opacity: 0.5)
                    
                    Text("\(Int((session?.score ?? 0) * 100))%")
                        .font(Typography.hero)
                        .contentTransition(.numericText())
                    
                    HStack(spacing: 4) {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundStyle(.green)
                        Text("\(session?.correctAnswers ?? 0)/\(session?.totalQuestions ?? 0) correct")
                            .font(Typography.body)
                            .foregroundStyle(theme.text.opacity(0.5))
                    }
                }
                .padding(.top, Space.xl)
                
                if let answers = session?.answers {
                    VStack(alignment: .leading, spacing: Space.sm) {
                        RWLabel(text: "Breakdown", opacity: 0.5)
                        
                        VStack(spacing: 0) {
                            ForEach(answers.indices, id: \.self) { i in
                                AnswerRowRedwood(
                                    index: i + 1,
                                    isCorrect: answers[i].isCorrect,
                                    timeSpent: answers[i].timeSpent
                                )
                                if i < answers.count - 1 {
                                    RWHairline(opacity: 0.1)
                                        .padding(.leading, Space.sm)
                                }
                            }
                        }
                        .padding(Space.xs)
                        .background(theme.text.opacity(0.03))
                        .clipShape(.rect(cornerRadius: Radius.md))
                        .overlay(
                            RoundedRectangle(cornerRadius: Radius.md)
                                .stroke(Palette.text(0.1), lineWidth: 1)
                        )
                    }
                }
                
                Button(action: onDone) {
                    Text("Done")
                        .font(Typography.body)
                        .fontWeight(.semibold)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, Space.sm)
                        .background(theme.accent)
                        .foregroundStyle(.white)
                        .clipShape(.rect(cornerRadius: Radius.sm))
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, Space.sm)
            .padding(.vertical, Space.sm)
        }
        .background(theme.background)
    }
}

struct AnswerRowRedwood: View {
    @Environment(\.appTheme) private var theme
    let index: Int
    let isCorrect: Bool
    let timeSpent: TimeInterval
    
    var body: some View {
        HStack(spacing: Space.sm) {
            Text("\(index)")
                .font(.system(size: 13, weight: .medium, design: .monospaced))
                .frame(width: 24, height: 24)
                .background(isCorrect ? Color.green.opacity(0.15) : Color.red.opacity(0.15))
                .foregroundStyle(isCorrect ? .green : .red)
                .clipShape(Circle())
            
            Image(systemName: isCorrect ? "checkmark" : "xmark")
                .font(.system(size: 11, weight: .semibold))
                .foregroundStyle(isCorrect ? .green : .red)
            
            Spacer()
            
            Text(String(format: "%.1fs", timeSpent))
                .font(.system(size: 12, weight: .medium, design: .monospaced))
                .foregroundStyle(theme.text.opacity(0.35))
        }
        .padding(.horizontal, Space.xs)
        .padding(.vertical, 6)
    }
}
