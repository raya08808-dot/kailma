import Foundation
import SwiftData
import Observation

@MainActor @Observable
final class OnboardingViewModel {
    var childName = ""
    var birthDate = Calendar.current.date(byAdding: .month, value: -24, to: Date()) ?? Date()
    var selectedRoutines: Set<RoutineKind> = [.meal, .bath]

    private let context: ModelContext
    init(context: ModelContext) { self.context = context }

    var canSave: Bool {
        !childName.trimmingCharacters(in: .whitespaces).isEmpty && !selectedRoutines.isEmpty
    }

    func toggle(_ routine: RoutineKind) {
        if selectedRoutines.contains(routine) { selectedRoutines.remove(routine) }
        else { selectedRoutines.insert(routine) }
    }

    func save() async {
        guard canSave else { return }
        context.insert(Child(name: childName.trimmingCharacters(in: .whitespaces), birthDate: birthDate))
        var settings: [RoutineSetting] = []
        for routine in RoutineKind.allCases {
            let s = RoutineSetting(routine: routine, isEnabled: selectedRoutines.contains(routine))
            context.insert(s); settings.append(s)
        }
        try? context.save()
        if await NotificationService.requestPermission() {
            for s in settings { await NotificationService.schedule(s) }
        }
    }
}
