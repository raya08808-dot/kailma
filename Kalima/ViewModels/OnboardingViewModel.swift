import Foundation
import SwiftData
import Observation

@MainActor @Observable
final class OnboardingViewModel {
    var motherName = ""
    var childName = ""
    var birthDate = Calendar.current.date(byAdding: .month, value: -24, to: Date()) ?? Date()
    var selectedRoutines: Set<RoutineKind> = [.meal, .play, .sleep]
    var remindersOn = true
    var reminderTime = Calendar.current.date(from: DateComponents(hour: 8, minute: 0)) ?? Date()

    private let context: ModelContext
    init(context: ModelContext) { self.context = context }

    /// Step 3 (about you) can continue only when both names are filled.
    var canContinueAboutYou: Bool {
        !motherName.trimmingCharacters(in: .whitespaces).isEmpty
            && !childName.trimmingCharacters(in: .whitespaces).isEmpty
    }

    var canSave: Bool { canContinueAboutYou && !selectedRoutines.isEmpty }

    func toggle(_ routine: RoutineKind) {
        if selectedRoutines.contains(routine) { selectedRoutines.remove(routine) }
        else { selectedRoutines.insert(routine) }
    }

    func save() async {
        guard canSave else { return }
        context.insert(Child(name: childName.trimmingCharacters(in: .whitespaces),
                             birthDate: birthDate,
                             motherName: motherName.trimmingCharacters(in: .whitespaces)))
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
