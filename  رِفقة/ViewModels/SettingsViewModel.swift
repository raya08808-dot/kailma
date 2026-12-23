import Foundation
import SwiftData
import Observation

@MainActor @Observable
final class SettingsViewModel {
    private let context: ModelContext
    private(set) var settings: [RoutineSetting] = []
    private(set) var child: Child?

    init(context: ModelContext) {
        self.context = context
        refresh()
    }

    func refresh() {
        child = try? context.fetch(FetchDescriptor<Child>()).first
        var all = (try? context.fetch(FetchDescriptor<RoutineSetting>())) ?? []
        // Older installs may miss the routines added later (الشرب، اللبس): add them switched off.
        for kind in RoutineKind.allCases where !all.contains(where: { $0.routine == kind }) {
            let setting = RoutineSetting(routine: kind, isEnabled: false)
            context.insert(setting)
            all.append(setting)
        }
        settings = all.sorted {
            (RoutineKind.allCases.firstIndex(of: $0.routine) ?? 0) < (RoutineKind.allCases.firstIndex(of: $1.routine) ?? 0)
        }
    }

    /// Both names must have at least one character.
    var profileIsValid: Bool {
        guard let child else { return true }
        return !child.name.trimmingCharacters(in: .whitespaces).isEmpty
            && !child.motherName.trimmingCharacters(in: .whitespaces).isEmpty
    }

    /// Trims spaces and saves the edited names / birth date.
    func saveProfile() {
        guard let child, profileIsValid else { return }
        child.name = child.name.trimmingCharacters(in: .whitespaces)
        child.motherName = child.motherName.trimmingCharacters(in: .whitespaces)
        try? context.save()
    }

    /// Call after any change to a routine (toggle, time) to save and reschedule its reminder.
    func update(_ setting: RoutineSetting) async {
        try? context.save()
        await NotificationService.schedule(setting)
        refresh()
    }
}
