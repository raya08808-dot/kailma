import SwiftUI
import SwiftData

/// "مشاركة مع الأخصائي": preview of the report, range chips and a share button (PDF).
struct ReportView: View {
    @State private var vm: ReportViewModel

    init(context: ModelContext) {
        _vm = State(initialValue: ReportViewModel(context: context))
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            VStack(alignment: .leading, spacing: 4) {
                Text("مشاركة مع الأخصائي").font(.title.bold())
                Text("راجعي الملخص قبل الإرسال")
                    .font(.subheadline).foregroundStyle(Theme.text2)
            }
            .accessibilityElement(children: .combine)
            .accessibilityAddTraits(.isHeader)

            HStack(spacing: 8) {
                ForEach(ReportRange.allCases) { r in
                    Button { vm.range = r } label: {
                        Text(r.rawValue)
                            .font(.subheadline.weight(.semibold))
                            .padding(.horizontal, 18).padding(.vertical, 8)
                            .foregroundStyle(vm.range == r ? Theme.background : Theme.text)
                            .background(vm.range == r ? Theme.mint : Theme.surface, in: Capsule())
                            .overlay(Capsule().stroke(Theme.border))
                    }
                    .buttonStyle(.plain)
                    .accessibilityAddTraits(vm.range == r ? .isSelected : [])
                }
            }

            if let data = vm.data {
                ScrollView {
                    ReportCard(data: data)
                        .clipShape(RoundedRectangle(cornerRadius: 28))
                }
            } else {
                Text("سجّلي أول كلمة أو إشارة عشان يتجهز التقرير")
                    .foregroundStyle(Theme.text2)
                    .frame(maxWidth: .infinity).padding(.top, 60)
            }

            Spacer(minLength: 0)

            if let url = vm.pdfURL, let data = vm.data {
                ShareLink(item: url, preview: SharePreview("تقرير \(data.childName)")) {
                    Text("مشاركة")
                }
                .buttonStyle(PrimaryButtonStyle())
                .accessibilityHint("يشارك التقرير كملف PDF")
            }
        }
        .padding(20)
        .background(Theme.background.ignoresSafeArea())
        .presentationBackground(Theme.background)
        .onAppear { vm.rebuild() }
    }
}

/// The paper-like page. Fixed colors so the PDF looks the same on any device.
struct ReportCard: View {
    let data: ReportData

    private let paper = Color(hex: 0xF5F1EA)
    private let ink = Color(hex: 0x2A1D12)
    private let muted = Color(hex: 0x7A6A5C)
    private let tile = Color(hex: 0xE8EEE9)
    private let accent = Color(hex: 0x8B5E4B)

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Text("تقرير تقدم \(data.childName)").font(.title3.bold())
                Spacer()
                Text("Rifqa").font(.caption).foregroundStyle(muted)
            }
            Text("العمر: \(data.ageText) · \(data.rangeText)")
                .font(.caption).foregroundStyle(muted)

            HStack(spacing: 10) {
                stat(data.words, "كلمة")
                stat(data.gestures, "إشارات")
                stat(data.practiceDays, "أيام تمرين")
            }

            ZStack {
                TrendShape(values: data.trend, dotsOnly: false)
                    .stroke(accent, style: StrokeStyle(lineWidth: 3, lineCap: .round, lineJoin: .round))
                TrendShape(values: data.trend, dotsOnly: true)
                    .fill(accent)
            }
            .frame(height: 90)
            .padding(.vertical, 6)
            .accessibilityHidden(true)

            Text("كلمات جديدة").font(.subheadline.bold())
            if data.newEntries.isEmpty {
                Text("ما فيه كلمات جديدة في هذي الفترة")
                    .font(.caption).foregroundStyle(muted)
            } else {
                ForEach(data.newEntries) { e in
                    HStack {
                        Text(e.text).font(.callout)
                        Spacer()
                        Text(e.dateText).font(.caption).foregroundStyle(muted)
                    }
                    .accessibilityElement(children: .combine)
                }
            }

            if !data.routines.isEmpty {
                Text("روتينات التمرين: \(data.routines)")
                    .font(.caption).foregroundStyle(muted).padding(.top, 4)
            }

            Text("هذا ملخص من ملاحظات الأم، وليس تشخيصًا.")
                .font(.caption2).foregroundStyle(muted)
                .padding(8).frame(maxWidth: .infinity, alignment: .leading)
                .overlay(RoundedRectangle(cornerRadius: 4).stroke(muted.opacity(0.5), lineWidth: 1))
        }
        .foregroundStyle(ink)
        .padding(20)
        .background(paper)
        .environment(\.layoutDirection, .rightToLeft)
        .environment(\.locale, Locale(identifier: "ar"))
    }

    private func stat(_ value: Int, _ label: String) -> some View {
        VStack(spacing: 2) {
            Text("\(value)").font(.system(size: 26, weight: .bold)).foregroundStyle(accent)
            Text(label).font(.caption).foregroundStyle(muted)
        }
        .frame(maxWidth: .infinity).padding(.vertical, 12)
        .background(tile, in: RoundedRectangle(cornerRadius: 12))
        .accessibilityElement(children: .combine)
    }
}

/// Simple line / dots drawn with paths (renders reliably into a PDF).
private struct TrendShape: Shape {
    let values: [Double]
    let dotsOnly: Bool

    func path(in rect: CGRect) -> Path {
        var path = Path()
        guard values.count > 1 else { return path }
        let lo = values.min() ?? 0
        let hi = max(values.max() ?? 1, lo + 1)
        let inset: CGFloat = 6
        let points = values.enumerated().map { i, v -> CGPoint in
            let x = rect.minX + inset + (rect.width - 2 * inset) * CGFloat(i) / CGFloat(values.count - 1)
            let y = rect.maxY - inset - (rect.height - 2 * inset) * CGFloat((v - lo) / (hi - lo))
            return CGPoint(x: x, y: y)
        }
        if dotsOnly {
            for p in points { path.addEllipse(in: CGRect(x: p.x - 4, y: p.y - 4, width: 8, height: 8)) }
        } else {
            path.move(to: points[0])
            for p in points.dropFirst() { path.addLine(to: p) }
        }
        return path
    }
}
