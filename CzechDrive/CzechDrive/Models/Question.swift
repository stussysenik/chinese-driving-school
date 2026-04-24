import SwiftData
import Foundation

@Model
final class Question {
    @Attribute(.unique) var id: String
    var text: String
    private var optionsData: Data
    var correctIndex: Int
    var imageKey: String?
    var explanation: String
    var chapterId: String
    var moduleId: String
    var difficulty: Int

    var options: [String] {
        get { (try? JSONDecoder().decode([String].self, from: optionsData)) ?? [] }
        set { optionsData = (try? JSONEncoder().encode(newValue)) ?? Data("[]".utf8) }
    }
    
    init(id: String, text: String, options: [String], correctIndex: Int, imageKey: String? = nil, explanation: String, chapterId: String, moduleId: String, difficulty: Int) {
        self.id = id
        self.text = text
        self.optionsData = (try? JSONEncoder().encode(options)) ?? Data("[]".utf8)
        self.correctIndex = correctIndex
        self.imageKey = imageKey
        self.explanation = explanation
        self.chapterId = chapterId
        self.moduleId = moduleId
        self.difficulty = difficulty
    }
}

struct QuestionDTO: Codable {
    let id: String
    let text: String
    let options: [String]
    let correctIndex: Int
    let imageKey: String?
    let explanation: String
    let chapterId: String
    let moduleId: String
    let difficulty: Int
}

struct Dataset: Codable {
    let version: String
    let language: String
    let modules: [ModuleDTO]
    let chapters: [ChapterDTO]
    let questions: [QuestionDTO]
}

struct ModuleDTO: Codable, Identifiable {
    let id: String
    let title: String
    let desc: String
}

struct ChapterDTO: Codable, Identifiable {
    let id: String
    let title: String
    let module: String
}
