import SwiftUI
import SwiftData
import Charts

struct KalimaProgressView: View {
    private let context: ModelContext
    @State private var vm: ProgressViewModel
    @State private var showReport = false

    init(context: ModelContext) {
        self.context = context
        _vm = State(initialValue: ProgressViewModel(context: context))
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Text("تقدم \(vm.child?.name ?? "")").font(.title.bold())
                    Text("آخر 5 أسابيع").font(.subheadline).foregroundStyle(Theme.text2)

                    VStack(spacing: 2) {
                        Text("\(vm.totalWords)").font(.system(size: 56, weight: .bold)).foregroundStyle(Theme.mint)
                        Text("كلمة حتى الآن").foregroundStyle(Theme.text2)
                    }
                    .frame(maxWidth: .infinity)

                    Chart(vm.points) { p in
                        LineMark(x: .value("الأسبوع", p.weekStart, unit: .weekOfYear),
                                 y: .value("الكلمات", p.total))
                            .foregroundStyle(Theme.mint)
                            .interpolationMethod(.monotone)
                        PointMark(x: .value("الأسبوع", p.weekStart, unit: .weekOfYear),
                                  y: .value("الكلمات", p.total))
                            .foregroundStyle(Theme.mint)
                    }
                    .frame(height: 160)
                    .accessibilityLabel("رسم بياني لعدد الكلمات خلال آخر 5 أسابيع")

                    HStack(spacing: 10) {
                        stat("\(vm.practiceDays)", "أيام تمرين")
                        stat("\(vm.totalGestures)", "إشارات")
                        stat("+\(vm.newThisWeek)", "هذا الأسبوع")
                    }

                    Text("التطبيق لا يشخّص ولا يقارن بين الأطفال. استشيري مختص النطق واللغة عند استمرار صعوبات الفهم أو التعبير، وراجعي السمع عند الاشتباه بمشكلة سمعية.")
                        .font(.caption).foregroundStyle(Theme.text2).padding().card()

                    Button { showReport = true } label: {
                        Label("مشاركة مع الأخصائي", systemImage: "square.and.arrow.up")
                            .font(.headline).foregroundStyle(Theme.mint)
                            .frame(maxWidth: .infinity, minHeight: 52)
                            .overlay(Capsule().stroke(Theme.mint, lineWidth: 2))
                    }
                }
                .padding(20)
            }
            .background(Theme.background)
            .toolbar(.hidden, for: .navigationBar)
            .sheet(isPresented: $showReport) { ReportView(context: context) }
            .onAppear { vm.refresh() }
        }
    }

    private func stat(_ value: String, _ label: String) -> some View {
        VStack(spacing: 4) {
            Text(value).font(.title2.bold())
            Text(label).font(.caption).foregroundStyle(Theme.text2)
        }
        .frame(maxWidth: .infinity).padding(.vertical, 12).card()
    }
}
