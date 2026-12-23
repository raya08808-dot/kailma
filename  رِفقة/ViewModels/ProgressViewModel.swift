import Foundation
import SwiftData
import Observation

struct WeekPoint: Identifiable {
    let id = UUID()
    let weekStart: Date
    let total: Int      // cumulative words until the end of that week
}

@MainActor @Observable
final class ProgressViewModel {
    private let context: ModelContext
    private let calendar = Calendar.current
    private(set) var child: Child?
    private(set) var points: [WeekPoint] = []
    private(set) var totalWords = 0
    private(set) var totalGestures = 0
    private(set) var practiceDays = 0
    private(set) var newThisWeek = 0

    init(context: ModelContext) {
        self.context = context
        refresh()
    }

    func refresh(now: Date = .now) {
        child = try? context.fetch(FetchDescriptor<Child>()).first
        let entries = child?.entries ?? []
        let words = entries.filter { $0.kind == .word }
        totalWords = words.count
        totalGestures = entries.filter { $0.kind == .gesture }.count
        practiceDays = Set((child?.completions ?? []).map { calendar.startOfDay(for: $0.date) }).count

        let thisWeek = calendar.dateInterval(of: .weekOfYear, for: now)
        newThisWeek = words.filter { thisWeek?.contains($0.date) ?? false }.count

        // cumulative words for the last 5 weeks
        points = (0..<5).reversed().compactMap { back in
            guard let start = calendar.date(byAdding: .weekOfYear, value: -back, to: thisWeek?.start ?? now),
                  let end = calendar.date(byAdding: .day, value: 7, to: start) else { return nil }
            return WeekPoint(weekStart: start, total: words.filter { $0.date < end }.count)
        }
    }

    /// Plain-text summary for the therapist (ShareLink). A PDF export can replace this later.
    var shareSummary: String {
        guard let child else { return "" }
        let f = DateFormatter(); f.dateStyle = .medium; f.locale = Locale(identifier: "ar")
        let recent = (child.entries ?? []).sorted { $0.date > $1.date }.prefix(10)
            .map { "• \($0.text) (\(f.string(from: $0.date)))" }.joined(separator: "\n")
        return """
        تقرير تقدم \(child.name)
        العمر: \(child.ageInMonths) شهر
        عدد الكلمات: \(totalWords)  |  الإشارات: \(totalGestures)
        أيام التمرين: \(practiceDays)

        آخر الكلمات والإشارات:
        \(recent)

        ملاحظة: هذا ملخص من الأم ولا يُعد تشخيصًا.
        """
    }
}
