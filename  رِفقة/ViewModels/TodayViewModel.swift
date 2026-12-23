import Foundation
import SwiftData
import Observation

@MainActor @Observable
final class TodayViewModel {
    private let context: ModelContext
    private let calendar = Calendar.current

    private(set) var child: Child?
    private(set) var routine: RoutineKind = .meal
    private(set) var card: RoutineCard = PhraseLibrary.cards[0].adapted(to: .word)
    private(set) var isDoneToday = false
    var showCelebration = false
    /// How many extra activities the mother asked for today ("نشاط ثاني").
    private var extraActivities = 0

    init(context: ModelContext) {
        self.context = context
        refresh()
    }

    var greeting: String {
        let mother = child?.motherName ?? ""
        return mother.isEmpty ? "صباح الخير" : "صباح الخير يا \(mother)"
    }

    /// Picks one routine per day (rotating through the enabled ones) and a different card each time it returns.
    func refresh(now: Date = .now) {
        child = try? context.fetch(FetchDescriptor<Child>()).first
        let enabled = enabledRoutines()
        let day = (calendar.ordinality(of: .day, in: .era, for: now) ?? 0) + extraActivities
        routine = enabled[day % enabled.count]
        card = PhraseLibrary.card(for: routine,
                                  level: child?.level ?? .word,
                                  variant: day / enabled.count)
        if extraActivities == 0 { isDoneToday = completion(on: now) != nil }
    }

    /// Called from the celebration screen: moves to the next card for today.
    func nextActivity() {
        extraActivities += 1
        isDoneToday = false
        refresh()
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
