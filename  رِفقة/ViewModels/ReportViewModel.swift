import Foundation
import SwiftData
import SwiftUI
import Observation

enum ReportRange: String, CaseIterable, Identifiable {
    case week = "أسبوع"
    case month = "شهر"
    case all = "الكل"
    var id: String { rawValue }
}

struct ReportEntry: Identifiable {
    let id = UUID()
    let text: String
    let dateText: String
}

struct ReportData {
    let childName: String
    let ageText: String
    let rangeText: String
    let words: Int
    let gestures: Int
    let practiceDays: Int
    let trend: [Double]
    let newEntries: [ReportEntry]
    let routines: String
}

/// Builds the one-page report the mother shares with the specialist, and exports it as a PDF.
@MainActor @Observable
final class ReportViewModel {
    private let context: ModelContext
    private(set) var data: ReportData?
    private(set) var pdfURL: URL?

    var range: ReportRange = .month {
        didSet { rebuild() }
    }

    init(context: ModelContext) {
        self.context = context
        rebuild()
    }

    func rebuild(now: Date = .now) {
        guard let child = try? context.fetch(FetchDescriptor<Child>()).first else {
            data = nil; pdfURL = nil; return
        }
        let cal = Calendar.current
        let today = cal.startOfDay(for: now)
        let entries = child.entries ?? []

        let start: Date
        switch range {
        case .week:  start = cal.date(byAdding: .day, value: -6, to: today) ?? today
        case .month: start = cal.date(byAdding: .day, value: -29, to: today) ?? today
        case .all:   start = min(entries.map { cal.startOfDay(for: $0.date) }.min() ?? today, today)
        }

        let words = entries.filter { $0.kind == .word }
        let gestures = entries.filter { $0.kind == .gesture }

        // 6 evenly spaced points: total words up to each date
        let span = now.timeIntervalSince(start)
        let trend: [Double] = (0..<6).map { i in
            let t = start.addingTimeInterval(span * Double(i) / 5)
            return Double(words.filter { $0.date <= t }.count)
        }

        let df = DateFormatter()
        df.locale = Locale(identifier: "ar@numbers=latn")
        df.setLocalizedDateFormatFromTemplate("d MMMM")

        let newEntries = entries
            .filter { $0.date >= start }
            .sorted { $0.date > $1.date }
            .prefix(6)
            .map { ReportEntry(text: $0.kind == .gesture ? "\($0.text) (إشارة)" : $0.text,
                               dateText: df.string(from: $0.date)) }

        let days = Set((child.completions ?? [])
            .filter { $0.date >= start }
            .map { cal.startOfDay(for: $0.date) }).count

        let settings = (try? context.fetch(FetchDescriptor<RoutineSetting>())) ?? []
        let routines = settings
            .filter { $0.isEnabled }
            .sorted { (RoutineKind.allCases.firstIndex(of: $0.routine) ?? 0) < (RoutineKind.allCases.firstIndex(of: $1.routine) ?? 0) }
            .map { $0.routine.title.replacingOccurrences(of: "وقت ", with: "") }
            .joined(separator: "، ")

        data = ReportData(
            childName: child.name,
            ageText: Self.ageText(months: child.ageInMonths),
            rangeText: "\(df.string(from: start)) – \(df.string(from: now))",
            words: words.count,
            gestures: gestures.count,
            practiceDays: days,
            trend: trend,
            newEntries: Array(newEntries),
            routines: routines)
        pdfURL = makePDF()
    }

    // MARK: - PDF

    private func makePDF() -> URL? {
        guard let data else { return nil }
        let safeName = data.childName.replacingOccurrences(of: "/", with: "-")
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("تقرير \(safeName).pdf")

        let renderer = ImageRenderer(content: ReportCard(data: data).frame(width: 480))
        renderer.proposedSize = ProposedViewSize(width: 480, height: nil)

        var ok = false
        renderer.render { size, render in
            var box = CGRect(origin: .zero, size: size)
            guard let pdf = CGContext(url as CFURL, mediaBox: &box, nil) else { return }
            pdf.beginPDFPage(nil)
            render(pdf)
            pdf.endPDFPage()
            pdf.closePDF()
            ok = true
        }
        return ok ? url : nil
    }

    // MARK: - Helpers

    static func ageText(months m: Int) -> String {
        let y = m / 12, r = m % 12
        let years: String
        switch y {
        case 0: years = ""
        case 1: years = "سنة"
        case 2: years = "سنتان"
        case 3...10: years = "\(y) سنوات"
        default: years = "\(y) سنة"
        }
        let rest: String
        switch r {
        case 0: rest = ""
        case 1: rest = "شهر"
        case 2: rest = "شهران"
        case 3...10: rest = "\(r) أشهر"
        default: rest = "\(r) شهرًا"
        }
        if years.isEmpty { return rest.isEmpty ? "أقل من شهر" : rest }
        return rest.isEmpty ? years : "\(years) و\(rest)"
    }
}
