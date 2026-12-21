import Foundation
import SwiftData
import Observation

@MainActor @Observable
final class SettingsViewModel {
    private let context: ModelContext
    private(set) var settings: [RoutineSetting] = []

    init(context: ModelContext) {
        self.context = context
        refresh()
    }

    func refresh() {
        let all = (try? context.fetch(FetchDescriptor<RoutineSetting>())) ?? []
        settings = all.sorted {
            (RoutineKind.allCases.firstIndex(of: $0.routine) ?? 0) < (RoutineKind.allCases.firstIndex(of: $1.routine) ?? 0)
        }
    }

    /// Call after any change to a routine (toggle, time) to save and reschedule its reminder.
    func update(_ setting: RoutineSetting) async {
        try? context.save()
        await NotificationService.schedule(setting)
        refresh()
    }
}
