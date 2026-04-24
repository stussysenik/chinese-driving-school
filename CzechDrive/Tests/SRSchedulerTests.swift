import XCTest
@testable import CzechDriveLib

final class SRSchedulerTests: XCTestCase {
    func testEaseFactorDecreasesOnLowQuality() {
        let review = SRReview(questionId: "Q001")
        let initialEase = review.easeFactor
        SRScheduler.update(review: review, quality: 1)
        XCTAssertLessThan(review.easeFactor, initialEase)
    }
    
    func testNextReviewDateInFuture() {
        let review = SRReview(questionId: "Q001")
        SRScheduler.update(review: review, quality: 5)
        XCTAssertGreaterThan(review.nextReviewDate, Date())
    }
}
