import Foundation
import SwiftData

/// How the child communicates today. Descriptive, not a diagnosis, and the mother can change it any time.
enum CommunicationLevel: Int, CaseIterable, Identifiable {
    case early = 1, word = 2, phrase = 3

    var id: Int { rawValue }

    var title: String {
        switch self {
        case .early: return "إشارة أو صوت أو صورة"
        case .word: return "كلمة واحدة"
        case .phrase: return "جملة من كلمتين أو أكثر"
        }
    }

    var subtitle: String {
        switch self {
        case .early: return "يتواصل غالبًا بالإشارة أو الصوت أو الصورة"
        case .word: return "يستخدم كلمات مفردة ليطلب أو يعلّق"
        case .phrase: return "يجمع كلمتين أو أكثر أحيانًا"
        }
    }
}

/// How the child usually asks for what he needs (a mother can pick several).
enum CommunicationMeans: String, CaseIterable, Identifiable {
    case picture, gesture, sound, word, phrase

    var id: String { rawValue }

    var title: String {
        switch self {
        case .picture: return "🖼️ صورة"
        case .gesture: return "👉 إشارة"
        case .sound: return "🔊 صوت"
        case .word: return "💬 كلمة"
        case .phrase: return "🗣️ جملة"
        }
    }
}

// CloudKit rules: every property has a default (or is optional), no @Attribute(.unique),
// relationships are optional and have an inverse.
@Model
final class Child {
    var name: String = ""
    var motherName: String = ""
    var birthDate: Date = Date()
    var createdAt: Date = Date()
    /// Stored as Int (CloudKit-safe). 1 = early, 2 = word, 3 = phrase.
    var languageLevelRaw: Int = 2

    @Relationship(deleteRule: .cascade, inverse: \WordEntry.child)
    var entries: [WordEntry]? = []

    @Relationship(deleteRule: .cascade, inverse: \DayCompletion.child)
    var completions: [DayCompletion]? = []

    init(name: String, birthDate: Date, motherName: String = "", level: CommunicationLevel = .word) {
        self.name = name
        self.motherName = motherName
        self.birthDate = birthDate
        self.languageLevelRaw = level.rawValue
    }

    var level: CommunicationLevel {
        get { CommunicationLevel(rawValue: languageLevelRaw) ?? .word }
        set { languageLevelRaw = newValue.rawValue }
    }

    /// Age in months (used for the screen subtitle and the therapist summary).
    var ageInMonths: Int {
        Calendar.current.dateComponents([.month], from: birthDate, to: Date()).month ?? 0
    }
}
