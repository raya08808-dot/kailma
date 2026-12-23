import Foundation
import SwiftData
import Observation

@MainActor @Observable
final class JournalViewModel {
    enum Filter: String, CaseIterable, Identifiable {
        case all = "الكل", words = "كلمات", gestures = "إشارات"
        var id: String { rawValue }
    }

    private let context: ModelContext
    private(set) var child: Child?
    private(set) var entries: [WordEntry] = []
    var filter: Filter = .all { didSet { refresh() } }
    var showAddSheet = false

    init(context: ModelContext) {
        self.context = context
        refresh()
    }

    var wordCount: Int { all.filter { $0.kind == .word }.count }
    var gestureCount: Int { all.filter { $0.kind == .gesture }.count }
    private var all: [WordEntry] { child?.entries ?? [] }

    func refresh() {
        child = try? context.fetch(FetchDescriptor<Child>()).first
        let sorted = all.sorted { $0.date > $1.date }
        switch filter {
        case .all:      entries = sorted
        case .words:    entries = sorted.filter { $0.kind == .word }
        case .gestures: entries = sorted.filter { $0.kind == .gesture }
        }
    }

    func delete(_ entry: WordEntry) {
        context.delete(entry)
        try? context.save()
        refresh()
    }
}
