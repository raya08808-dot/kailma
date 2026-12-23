import Foundation
import SwiftData

enum RoutineKind: String, CaseIterable, Codable, Identifiable {
    // The six daily situations chosen by the team. Raw values are stored in SwiftData / CloudKit.
    case meal, drink, play, dress, bath, sleep
    var id: String { rawValue }

    var title: String {
        switch self {
        case .meal:  return "الأكل"
        case .drink: return "الشرب"
        case .play:  return "اللعب"
        case .dress: return "اللبس"
        case .bath:  return "الاستحمام"
        case .sleep: return "النوم"
        }
    }
    var emoji: String {
        switch self {
        case .meal:  return "🍽️"
        case .drink: return "🥤"
        case .play:  return "🧸"
        case .dress: return "👕"
        case .bath:  return "🛁"
        case .sleep: return "🌙"
        }
    }
}

/// One row per routine the mother chose, with its reminder time.
@Model
final class RoutineSetting {
    var routineRaw: String = RoutineKind.meal.rawValue
    var isEnabled: Bool = true
    var reminderHour: Int = 8
    var reminderMinute: Int = 0
    var remindersOn: Bool = true

    var routine: RoutineKind {
        get { RoutineKind(rawValue: routineRaw) ?? .meal }
        set { routineRaw = newValue.rawValue }
    }

    init(routine: RoutineKind, isEnabled: Bool = true, hour: Int = 8, minute: Int = 0) {
        self.routineRaw = routine.rawValue
        self.isEnabled = isEnabled
        self.reminderHour = hour
        self.reminderMinute = minute
    }
}

/// "Done" pressed for a day.
@Model
final class DayCompletion {
    var date: Date = Date()          // start of the day
    var routineRaw: String = RoutineKind.meal.rawValue
    var child: Child?

    var routine: RoutineKind {
        get { RoutineKind(rawValue: routineRaw) ?? .meal }
        set { routineRaw = newValue.rawValue }
    }

    init(date: Date, routine: RoutineKind, child: Child?) {
        self.date = date
        self.routineRaw = routine.rawValue
        self.child = child
    }
}
