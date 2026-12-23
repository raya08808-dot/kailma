import Foundation
import SwiftData

enum EntryKind: String, CaseIterable, Codable {
    case word, gesture
}

@Model
final class WordEntry {
    var text: String = ""
    // Stored as a raw String so CloudKit sync stays simple.
    var kindRaw: String = EntryKind.word.rawValue
    var date: Date = Date()
    var child: Child?

    var kind: EntryKind {
        get { EntryKind(rawValue: kindRaw) ?? .word }
        set { kindRaw = newValue.rawValue }
    }

    init(text: String, kind: EntryKind, date: Date, child: Child?) {
        self.text = text
        self.kindRaw = kind.rawValue
        self.date = date
        self.child = child
    }
}
