import Foundation
import SwiftData
import Observation

/// Answer scale used by the descriptive questions.
enum Frequency: String, CaseIterable, Identifiable {
    case often, sometimes, rarely

    var id: String { rawValue }

    var title: String {
        switch self {
        case .often: return "أغلب الأوقات"
        case .sometimes: return "أحيانًا"
        case .rarely: return "نادرًا"
        }
    }
}

@MainActor @Observable
final class OnboardingViewModel {
    var motherName = ""
    var childName = ""
    var birthDate = Calendar.current.date(byAdding: .year, value: -5, to: Date()) ?? Date()
    var selectedRoutines: Set<RoutineKind> = [.meal, .play, .sleep]
    var remindersOn = true
    var reminderTime = Calendar.current.date(from: DateComponents(hour: 8, minute: 0)) ?? Date()

    // Descriptive questions (step 4)
    var understanding: Frequency = .sometimes
    var choosing: Frequency = .sometimes
    var means: Set<CommunicationMeans> = []
    /// Set only when the mother picks a level herself; otherwise we use the suggestion.
    var chosenLevel: CommunicationLevel?

    private let context: ModelContext
    init(context: ModelContext) { self.context = context }

    /// Step 3 (about you) can continue only when both names are filled.
    var canContinueAboutYou: Bool {
        !motherName.trimmingCharacters(in: .whitespaces).isEmpty
            && !childName.trimmingCharacters(in: .whitespaces).isEmpty
    }

    var canSave: Bool { canContinueAboutYou && !selectedRoutines.isEmpty }

    /// Draft rule (pending specialist review): the most advanced way the child usually uses.
    var suggestedLevel: CommunicationLevel {
        if understanding == .rarely && choosing == .rarely { return .early }
        if means.contains(.phrase) { return .phrase }
        if means.contains(.word) { return .word }
        return .early
    }

    var level: CommunicationLevel { chosenLevel ?? suggestedLevel }

    func toggle(_ routine: RoutineKind) {
        if selectedRoutines.contains(routine) { selectedRoutines.remove(routine) }
        else { selectedRoutines.insert(routine) }
    }

    func toggle(_ item: CommunicationMeans) {
        if means.contains(item) { means.remove(item) } else { means.insert(item) }
    }

    func save() async {
        guard canSave else { return }
        context.insert(Child(name: childName.trimmingCharacters(in: .whitespaces),
                             birthDate: birthDate,
                             motherName: motherName.trimmingCharacters(in: .whitespaces),
                             level: level))
        let time = Calendar.current.dateComponents([.hour, .minute], from: reminderTime)
        var settings: [RoutineSetting] = []
        for routine in RoutineKind.allCases {
            let s = RoutineSetting(routine: routine,
                                   isEnabled: selectedRoutines.contains(routine),
                                   hour: time.hour ?? 8,
                                   minute: time.minute ?? 0)
            s.remindersOn = remindersOn
            context.insert(s); settings.append(s)
        }
        try? context.save()
        if remindersOn, await NotificationService.requestPermission() {
            for s in settings { await NotificationService.schedule(s) }
        }
    }
}
