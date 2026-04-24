import SwiftData
import Foundation

@Model
final class SRReview {
    @Attribute(.unique) var questionId: String
    var interval: Double
    var repetition: Int
    var easeFactor: Double
    var nextReviewDate: Date
    var lastReviewDate: Date?
    var totalReviews: Int
    var correctStreak: Int
    
    init(questionId: String) {
        self.questionId = questionId
        self.interval = 0
        self.repetition = 0
        self.easeFactor = 2.5
        self.nextReviewDate = Date()
        self.totalReviews = 0
        self.correctStreak = 0
    }
}
