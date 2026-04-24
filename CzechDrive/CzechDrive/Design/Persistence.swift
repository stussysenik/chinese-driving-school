import Foundation
import SwiftData

enum PersistenceController {
    @MainActor
    static func sharedContainer() -> ModelContainer {
        let schema = Schema([Question.self, QuizSession.self, SRReview.self])
        let configuration = ModelConfiguration("CzechDrive-v2", schema: schema)

        do {
            return try ModelContainer(for: schema, configurations: [configuration])
        } catch {
            let fallback = ModelConfiguration(schema: schema, isStoredInMemoryOnly: true)
            return try! ModelContainer(for: schema, configurations: [fallback])
        }
    }
}
