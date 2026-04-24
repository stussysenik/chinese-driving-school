import SwiftUI
import SwiftData

// MARK: - JournalView (Ported from JournalEditor)
// Daily quiz journal with mood tracking, word count, calendar
struct JournalView: View {
    @Environment(\.appTheme) private var theme
    @Environment(\.modelContext) private var context
    @Query(sort: \QuizSession.startDate, order: .reverse) private var sessions: [QuizSession]
    
    @State private var selectedDate = Date()
    @State private var mood: String? = nil
    @State private var tags: [String] = []
    @State private var note = ""
    @State private var calendarOpen = true
    
    let moods = [
        ("😊", "Good"), ("😐", "Okay"), ("😤", "Frustrated"),
        ("🤓", "Focused"), ("😴", "Tired"), ("🎉", "Excited")
    ]
    
    var todaySessions: [QuizSession] {
        let cal = Calendar.current
        return sessions.filter { cal.isDate($0.startDate, inSameDayAs: selectedDate) }
    }
    
    var totalCorrect: Int {
        todaySessions.reduce(0) { $0 + $1.correctAnswers }
    }
    
    var totalQuestions: Int {
        todaySessions.reduce(0) { $0 + $1.totalQuestions }
    }
    
    var body: some View {
        VStack(spacing: 0) {
            // Header
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(selectedDate, style: .date)
                        .font(Typography.title)
                    Text("\(todaySessions.count) sessions · \(totalCorrect)/\(totalQuestions) correct")
                        .font(Typography.caption)
                        .foregroundStyle(theme.text.opacity(0.4))
                }
                Spacer()
                Button {
                    withAnimation {
                        calendarOpen.toggle()
                    }
                } label: {
                    Image(systemName: calendarOpen ? "chevron.down" : "chevron.right")
                        .font(.system(size: 11))
                        .foregroundStyle(theme.text.opacity(0.5))
                }
            }
            .padding(.horizontal, Space.sm)
            .padding(.vertical, Space.xs)
            
            if calendarOpen {
                // Mini calendar
                CalendarStrip(selectedDate: $selectedDate)
                    .padding(.horizontal, Space.sm)
                    .padding(.bottom, Space.xs)
            }
            
            RWHairline(opacity: 0.1)
            
            // Mood picker
            VStack(alignment: .leading, spacing: Space.xs) {
                RWLabel(text: "Mood", opacity: 0.5)
                FlowLayout(spacing: 8) {
                    ForEach(moods, id: \.1) { emoji, label in
                        RWMoodTag(
                            emoji: emoji,
                            label: label,
                            isSelected: mood == label
                        ) {
                            withAnimation(.spring(response: 0.2)) {
                                mood = (mood == label) ? nil : label
                            }
                        }
                    }
                }
            }
            .padding(Space.sm)
            
            RWHairline(opacity: 0.1)
            
            // Session list
            ScrollView {
                if todaySessions.isEmpty {
                    RWEmptyState(text: "No sessions today. Take a quiz!")
                        .padding(.top, Space.xl)
                } else {
                    VStack(spacing: 0) {
                        ForEach(todaySessions) { session in
                            SessionRow(session: session)
                            if session.id != todaySessions.last?.id {
                                RWHairline(opacity: 0.1)
                                    .padding(.leading, Space.sm)
                            }
                        }
                    }
                }
            }
            
            // Note field
            VStack(spacing: 0) {
                RWHairline(opacity: 0.1)
                TextField("Notes...", text: $note, axis: .vertical)
                    .font(Typography.bodySmall)
                    .lineLimit(3...6)
                    .padding(Space.sm)
            }
        }
        .background(theme.background)
    }
}

// MARK: - Session Row
struct SessionRow: View {
    @Environment(\.appTheme) private var theme
    let session: QuizSession
    
    var body: some View {
        HStack(spacing: Space.sm) {
            VStack(alignment: .leading, spacing: 2) {
                Text(session.startDate, style: .time)
                    .font(Typography.bodySmall)
                if let moduleId = session.moduleId {
                    Text("Module \(moduleId)")
                        .font(Typography.caption)
                        .foregroundStyle(theme.text.opacity(0.4))
                }
            }
            
            Spacer()
            
            let pct = session.totalQuestions > 0 ? Double(session.correctAnswers) / Double(session.totalQuestions) : 0
            Text("\(Int(pct * 100))%")
                .font(.system(size: 13, weight: .semibold, design: .monospaced))
                .foregroundStyle(pct >= 0.8 ? .green : pct >= 0.5 ? theme.accent : .red)
            
            Text("\(session.correctAnswers)/\(session.totalQuestions)")
                .font(Typography.caption)
                .foregroundStyle(theme.text.opacity(0.35))
        }
        .padding(.horizontal, Space.sm)
        .padding(.vertical, 10)
    }
}

// MARK: - Calendar Strip
struct CalendarStrip: View {
    @Environment(\.appTheme) private var theme
    @Binding var selectedDate: Date
    
    var body: some View {
        let week = Calendar.current.weekDates(for: selectedDate)
        HStack(spacing: 8) {
            ForEach(week, id: \.self) { date in
                let isSelected = Calendar.current.isDate(date, inSameDayAs: selectedDate)
                Button {
                    withAnimation(.spring(response: 0.2)) {
                        selectedDate = date
                    }
                } label: {
                    VStack(spacing: 4) {
                        Text(date, format: .dateTime.weekday(.abbreviated))
                            .font(.system(size: 9, weight: .medium))
                        Text(date, format: .dateTime.day())
                            .font(.system(size: 15, weight: isSelected ? .semibold : .regular))
                    }
                    .frame(width: 40, height: 50)
                    .background(isSelected ? theme.accent.opacity(0.15) : .clear)
                    .foregroundStyle(isSelected ? theme.accent : theme.text.opacity(0.6))
                    .clipShape(.rect(cornerRadius: Radius.sm))
                }
                .buttonStyle(.plain)
            }
        }
    }
}

// MARK: - Flow Layout
struct FlowLayout: Layout {
    var spacing: CGFloat = 8
    
    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let result = FlowResult(in: proposal.width ?? 0, subviews: subviews, spacing: spacing)
        return result.size
    }
    
    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let result = FlowResult(in: bounds.width, subviews: subviews, spacing: spacing)
        for (index, subview) in subviews.enumerated() {
            subview.place(at: CGPoint(x: bounds.minX + result.positions[index].x, y: bounds.minY + result.positions[index].y), proposal: .unspecified)
        }
    }
    
    struct FlowResult {
        var size: CGSize = .zero
        var positions: [CGPoint] = []
        
        init(in maxWidth: CGFloat, subviews: Subviews, spacing: CGFloat) {
            var x: CGFloat = 0
            var y: CGFloat = 0
            var rowHeight: CGFloat = 0
            
            for subview in subviews {
                let size = subview.sizeThatFits(.unspecified)
                if x + size.width > maxWidth && x > 0 {
                    x = 0
                    y += rowHeight + spacing
                    rowHeight = 0
                }
                positions.append(CGPoint(x: x, y: y))
                rowHeight = max(rowHeight, size.height)
                x += size.width + spacing
            }
            
            self.size = CGSize(width: maxWidth, height: y + rowHeight)
        }
    }
}

// MARK: - Calendar Helper
extension Calendar {
    func weekDates(for date: Date) -> [Date] {
        guard let startOfWeek = self.date(from: self.dateComponents([.yearForWeekOfYear, .weekOfYear], from: date)) else { return [] }
        return (0..<7).compactMap { self.date(byAdding: .day, value: $0, to: startOfWeek) }
    }
}
