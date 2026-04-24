import Foundation
import SwiftData

enum QuizMode: String, CaseIterable, Hashable {
    case test, learn, review, swipe
}

@MainActor
@Observable
final class QuizEngine {
    private let context: ModelContext
    private var allQuestions: [Question] = []
    private var queue: [Question] = []
    
    var currentQuestion: Question?
    var currentIndex = 0
    var selectedOption: Int?
    var showExplanation = false
    var isCorrect = false
    var session: QuizSession?
    var mode: QuizMode = .test
    var answerTimes: [TimeInterval] = []
    private var questionStartTime: Date?
    
    init(context: ModelContext) {
        self.context = context
    }
    
    func loadQuestions(moduleId: String? = nil, chapterId: String? = nil, mode: QuizMode = .test) async {
        self.mode = mode
        let descriptor = FetchDescriptor<Question>(
            sortBy: [SortDescriptor(\.difficulty)]
        )
        allQuestions = (try? context.fetch(descriptor)) ?? []
        
        if let moduleId {
            allQuestions = allQuestions.filter { $0.moduleId == moduleId }
        }
        if let chapterId {
            allQuestions = allQuestions.filter { $0.chapterId == chapterId }
        }
        
        if mode == .review {
            await loadReviewQueue()
        } else {
            queue = allQuestions.shuffled()
        }
        
        session = QuizSession(moduleId: moduleId, chapterId: chapterId, totalQuestions: queue.count)
        currentIndex = 0
        advance()
    }
    
    private func loadReviewQueue() async {
        let descriptor = FetchDescriptor<SRReview>()
        let reviews = (try? context.fetch(descriptor)) ?? []
        let due = reviews.filter { $0.nextReviewDate <= Date() }.map(\.questionId)
        queue = allQuestions.filter { due.contains($0.id) }.shuffled()
        if queue.isEmpty {
            queue = allQuestions.shuffled().prefix(10).map { $0 }
        }
    }
    
    func selectOption(_ index: Int) {
        guard !showExplanation else { return }
        selectedOption = index
        showExplanation = true
        isCorrect = index == currentQuestion?.correctIndex
        
        if let start = questionStartTime {
            answerTimes.append(Date().timeIntervalSince(start))
        }
        
        if isCorrect {
            session?.correctAnswers += 1
        }
        
        if let q = currentQuestion {
            let answer = SessionAnswer(
                questionId: q.id,
                selectedIndex: index,
                isCorrect: isCorrect,
                timeSpent: answerTimes.last ?? 0
            )
            session?.answers.append(answer)
            updateSR(q, isCorrect: isCorrect)
        }
    }
    
    private func updateSR(_ question: Question, isCorrect: Bool) {
        let questionId = question.id
        let descriptor = FetchDescriptor<SRReview>(predicate: #Predicate { $0.questionId == questionId })
        let review = (try? context.fetch(descriptor))?.first ?? SRReview(questionId: questionId)
        SRScheduler.update(review: review, quality: isCorrect ? 5 : 1)
        context.insert(review)
        try? context.save()
    }
    
    func next() {
        currentIndex += 1
        advance()
    }

    func registerSwipeResult(knewIt: Bool) {
        guard let question = currentQuestion else { return }

        if let start = questionStartTime {
            answerTimes.append(Date().timeIntervalSince(start))
        }

        if knewIt {
            session?.correctAnswers += 1
        }

        let answer = SessionAnswer(
            questionId: question.id,
            selectedIndex: knewIt ? question.correctIndex : -1,
            isCorrect: knewIt,
            timeSpent: answerTimes.last ?? 0
        )
        session?.answers.append(answer)
        updateSR(question, isCorrect: knewIt)
        currentIndex += 1
        advance()
    }
    
    private func advance() {
        guard currentIndex < queue.count else {
            currentQuestion = nil
            session?.endDate = Date()
            try? context.save()
            return
        }
        currentQuestion = queue[currentIndex]
        selectedOption = nil
        showExplanation = false
        questionStartTime = Date()
    }
    
    var progress: Double {
        guard !queue.isEmpty else { return 0 }
        return Double(currentIndex) / Double(queue.count)
    }
    
    var isFinished: Bool {
        currentQuestion == nil
    }
}
