import Foundation
import SwiftData
import Observation

enum GesturePreset: String, CaseIterable, Identifiable {
    case point = "أشار", wave = "لوّح", raiseHands = "رفع يديه",
         reach = "مدّ يده", clap = "صفّق", nod = "هزّ رأسه"
    var id: String { rawValue }
    var emoji: String {
        switch self {
        case .point: return "☝️"
        case .wave: return "👋"
        case .raiseHands: return "🙌"
        case .reach: return "🤲"
        case .clap: return "👏"
        case .nod: return "🙂"
        }
    }
}

@MainActor @Observable
final class AddEntryViewModel {
    var kind: EntryKind = .word
    var wordText = ""
    var selectedGesture: GesturePreset? = .point
    var customGesture = ""
    var date = Date()

    private let context: ModelContext
    private let child: Child?
    init(context: ModelContext, child: Child?) {
        self.context = context
        self.child = child
    }

    private var finalText: String {
        switch kind {
        case .word: return wordText.trimmingCharacters(in: .whitespaces)
        case .gesture:
            let custom = customGesture.trimmingCharacters(in: .whitespaces)
            return custom.isEmpty ? (selectedGesture?.rawValue ?? "") : custom
        }
    }
    var canSave: Bool { child != nil && !finalText.isEmpty }
    var saveTitle: String { kind == .word ? "حفظ الكلمة" : "حفظ الإشارة" }

    /// Returns the saved text (for the confirmation toast), or nil if it could not be saved.
    func save() -> String? {
        guard canSave else { return nil }
        let text = finalText
        context.insert(WordEntry(text: text, kind: kind, date: date, child: child))
        try? context.save()
        return text
    }
}

