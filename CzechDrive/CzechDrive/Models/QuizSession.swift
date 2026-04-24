import SwiftData
import Foundation

@Model
final class QuizSession {
    @Attribute(.unique) var id: UUID
    var startDate: Date
    var endDate: Date?
    var moduleId: String?
    var chapterId: String?
    var totalQuestions: Int
    var correctAnswers: Int
    var answers: [SessionAnswer]
    
    var score: Double {
        guard totalQuestions > 0 else { return 0 }
        return Double(correctAnswers) / Double(totalQuestions)
    }
    
    init(moduleId: String? = nil, chapterId: String? = nil, totalQuestions: Int = 0) {
        self.id = UUID()
        self.startDate = Date()
        self.moduleId = moduleId
        self.chapterId = chapterId
        self.totalQuestions = totalQuestions
        self.correctAnswers = 0
        self.answers = []
    }
}

struct SessionAnswer: Codable {
    let questionId: String
    let selectedIndex: Int
    let isCorrect: Bool
    let timeSpent: TimeInterval
}
