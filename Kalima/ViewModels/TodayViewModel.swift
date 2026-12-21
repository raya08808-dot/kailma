import Foundation
import SwiftData
import Observation

@MainActor @Observable
final class TodayViewModel {
    private let context: ModelContext
    private let calendar = Calendar.current

    private(set) var child: Child?
    private(set) var routine: RoutineKind = .meal
    private(set) var phrase: Phrase = PhraseLibrary.all[0]
    private(set) var isDoneToday = false
    var showCelebration = false

    init(context: ModelContext) {
        self.context = context
        refresh()
    }

    var greeting: String { "صباح الخير" }

    /// Picks one phrase per day, rotating through the routines the mother enabled.
    func refresh(now: Date = .now) {
        child = try? context.fetch(FetchDescriptor<Child>()).first
        let enabled = enabledRoutines()
        let day = calendar.ordinality(of: .day, in: .era, for: now) ?? 0
        routine = enabled[day % enabled.count]
        let list = PhraseLibrary.phrases(for: routine)
        phrase = list[(day / enabled.count) % list.count]
        isDoneToday = completion(on: now) != nil
    }

    func markDone(now: Date = .now) {
        guard let child, !isDoneToday else { return }
        context.insert(DayCompletion(date: calendar.startOfDay(for: now), routine: routine, child: child))
        try? context.save()
        isDoneToday = true
        showCelebration = true
    }

    private func enabledRoutines() -> [RoutineKind] {
        let settings = (try? context.fetch(FetchDescriptor<RoutineSetting>())) ?? []
        let enabled = settings.filter { $0.isEnabled }.map { $0.routine }
        return enabled.isEmpty ? [.meal, .bath] : enabled
    }

    private func completion(on date: Date) -> DayCompletion? {
        child?.completions?.first { calendar.isDate($0.date, inSameDayAs: date) }
    }
}
