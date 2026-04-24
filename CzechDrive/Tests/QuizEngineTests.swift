import XCTest
@testable import CzechDriveLib

final class QuizEngineTests: XCTestCase {
    func testSRSchedulerUpdate() {
        let review = SRReview(questionId: "Q001")
        SRScheduler.update(review: review, quality: 5)
        XCTAssertEqual(review.repetition, 1)
        XCTAssertEqual(review.interval, 1)
        
        SRScheduler.update(review: review, quality: 5)
        XCTAssertEqual(review.repetition, 2)
        XCTAssertEqual(review.interval, 6)
        
        SRScheduler.update(review: review, quality: 5)
        XCTAssertEqual(review.repetition, 3)
        XCTAssertGreaterThan(review.interval, 6)
    }
    
    func testSRSchedulerFailureReset() {
        let review = SRReview(questionId: "Q001")
        SRScheduler.update(review: review, quality: 5)
        SRScheduler.update(review: review, quality: 5)
        XCTAssertEqual(review.repetition, 2)
        
        SRScheduler.update(review: review, quality: 1)
        XCTAssertEqual(review.repetition, 0)
        XCTAssertEqual(review.interval, 1)
    }
    
    func testTranslatorCache() {
        let translator = Translator()
        let t1 = translator.translate("Pravidla provozu")
        let t2 = translator.translate("Pravidla provozu")
        XCTAssertEqual(t1, t2)
        XCTAssertEqual(t1, "Traffic Rules")
    }
}
