import SwiftUI
import Observation

enum AccentOption: String, CaseIterable, Identifiable {
    case coral
    case jade
    case ink
    case saffron

    var id: String { rawValue }

    var title: String {
        switch self {
        case .coral: return "Coral"
        case .jade: return "Jade"
        case .ink: return "Ink"
        case .saffron: return "Saffron"
        }
    }

    var color: Color {
        switch self {
        case .coral: return Color(hex: "E85D5D")
        case .jade: return Color(hex: "217A6B")
        case .ink: return Color(hex: "355C7D")
        case .saffron: return Color(hex: "C57B1C")
        }
    }
}

enum StudyLanguage: String, CaseIterable, Identifiable {
    case czech
    case chinese
    case bilingual

    var id: String { rawValue }

    var title: String {
        switch self {
        case .czech: return "Czech"
        case .chinese: return "Chinese"
        case .bilingual: return "Bilingual"
        }
    }

    var shortLabel: String {
        switch self {
        case .czech: return "CZ"
        case .chinese: return "中文"
        case .bilingual: return "CZ+中文"
        }
    }

    var translationTarget: String {
        switch self {
        case .czech: return "cs"
        case .chinese, .bilingual: return "zh-Hans"
        }
    }

    var next: StudyLanguage {
        switch self {
        case .czech: return .chinese
        case .chinese: return .bilingual
        case .bilingual: return .czech
        }
    }
}

@MainActor
@Observable
final class AppSettings {
    private let defaults: UserDefaults

    var accent: AccentOption {
        didSet { defaults.set(accent.rawValue, forKey: Keys.accent) }
    }

    var studyLanguage: StudyLanguage {
        didSet { defaults.set(studyLanguage.rawValue, forKey: Keys.studyLanguage) }
    }

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        self.accent = AccentOption(rawValue: defaults.string(forKey: Keys.accent) ?? "") ?? .coral
        self.studyLanguage = StudyLanguage(rawValue: defaults.string(forKey: Keys.studyLanguage) ?? "") ?? .bilingual
    }

    var theme: AppTheme {
        .themed(accent: accent.color)
    }

    private enum Keys {
        static let accent = "app.accent"
        static let studyLanguage = "app.studyLanguage"
    }
}
