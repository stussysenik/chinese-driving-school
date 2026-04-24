import Foundation

enum SRScheduler {
    static func update(review: SRReview, quality: Int) {
        let q = max(0, min(5, quality))
        review.totalReviews += 1
        
        if q < 3 {
            review.repetition = 0
            review.interval = 1
            review.correctStreak = 0
        } else {
            review.correctStreak += 1
            review.repetition += 1
            review.interval = review.repetition == 1 ? 1 : (review.repetition == 2 ? 6 : review.interval * review.easeFactor)
        }
        
        let penalty = Double(5 - q)
        let easeDelta = 0.1 - penalty * (0.08 + penalty * 0.02)
        review.easeFactor = max(1.3, review.easeFactor + easeDelta)
        review.lastReviewDate = Date()
        review.nextReviewDate = Calendar.current.date(byAdding: .day, value: max(1, Int(review.interval)), to: Date()) ?? Date()
    }
}
