import Foundation
import SwiftData

enum DataImporter {
    static func seedIfNeeded(context: ModelContext) throws {
        let descriptor = FetchDescriptor<Question>()
        let existing = try context.fetch(descriptor).count
        guard existing == 0 else { return }
        
        guard let url = Bundle.main.url(forResource: "questions", withExtension: "json"),
              let data = try? Data(contentsOf: url) else {
            print("questions.json not found, generating sample data")
            try seedSampleData(context: context)
            return
        }
        
        let dataset = try JSONDecoder().decode(Dataset.self, from: data)
        for dto in dataset.questions {
            let q = Question(
                id: dto.id,
                text: dto.text,
                options: dto.options,
                correctIndex: dto.correctIndex,
                imageKey: dto.imageKey,
                explanation: dto.explanation,
                chapterId: dto.chapterId,
                moduleId: dto.moduleId,
                difficulty: dto.difficulty
            )
            context.insert(q)
        }
        try context.save()
    }
    
    private static func seedSampleData(context: ModelContext) throws {
        let q1 = Question(
            id: "Q0001",
            text: "Jaká je maximální povolená rychlost v obci?",
            options: ["30 km/h", "50 km/h", "60 km/h", "90 km/h"],
            correctIndex: 1,
            explanation: "V obci je maximální povolená rychlost 50 km/h.",
            chapterId: "A3",
            moduleId: "A",
            difficulty: 1
        )
        context.insert(q1)
        try context.save()
    }
}
