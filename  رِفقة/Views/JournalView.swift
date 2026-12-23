import SwiftUI
import SwiftData

struct JournalView: View {
    private let context: ModelContext
    @State private var vm: JournalViewModel
    @State private var toast: String?

    init(context: ModelContext) {
        self.context = context
        _vm = State(initialValue: JournalViewModel(context: context))
    }

    var body: some View {
        NavigationStack {
            ZStack(alignment: .bottomLeading) {
                ScrollView {
                    VStack(alignment: .leading, spacing: 12) {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("دفتر كلمات \(vm.child?.name ?? "")").font(.title.bold())
                            Text("\(vm.wordCount) كلمة · \(vm.gestureCount) إشارات")
                                .font(.subheadline).foregroundStyle(Theme.text2)
                        }
                        .accessibilityElement(children: .combine)
                        .accessibilityAddTraits(.isHeader)

                        Picker("تصفية القائمة", selection: $vm.filter) {
                            ForEach(JournalViewModel.Filter.allCases) { Text($0.rawValue).tag($0) }
                        }
                        .pickerStyle(.segmented)

                        if vm.entries.isEmpty {
                            emptyState
                        } else {
                            ForEach(vm.entries) { entry in row(entry) }
                        }
                    }
                    .padding(20)
                    .padding(.bottom, 80)
                }

                Button { vm.showAddSheet = true } label: {
                    Image(systemName: "plus").font(.title.bold())
                        .foregroundStyle(Theme.background)
                        .frame(width: 60, height: 60)
                        .background(Theme.coral, in: Circle())
                }
                .padding(22)
                .accessibilityLabel("إضافة كلمة أو إشارة")

                if let toast {
                    Text("تمت إضافة «\(toast)» 🎉")
                        .padding(14).card()
                        .frame(maxHeight: .infinity, alignment: .top)
                        .transition(.move(edge: .top).combined(with: .opacity))
                }
            }
            .background(Theme.background)
            .toolbar(.hidden, for: .navigationBar)
            .sheet(isPresented: $vm.showAddSheet) {
                AddEntryView(context: context, child: vm.child) { text in
                    vm.refresh()
                    withAnimation { toast = text }
                    UIAccessibility.post(notification: .announcement,
                                         argument: "تمت إضافة \(text)")
                    Task {
                        try? await Task.sleep(for: .seconds(2.5))
                        withAnimation { toast = nil }
                    }
                }
            }
            .onAppear { vm.refresh() }
        }
    }

    private func row(_ entry: WordEntry) -> some View {
        HStack(spacing: 12) {
            Text(entry.kind == .word ? String(entry.text.prefix(1)) : "✋")
                .font(.headline).foregroundStyle(Theme.mint)
                .frame(width: 42, height: 42)
                .background(Theme.surface2, in: RoundedRectangle(cornerRadius: 14))
                .accessibilityHidden(true)
            Text(entry.text).font(.title3.weight(.semibold))
            Spacer()
            Text(entry.date, style: .date).font(.caption).foregroundStyle(Theme.text2)
        }
        .padding(12).card()
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(entry.kind == .word ? "كلمة" : "إشارة"): \(entry.text)، \(entry.date.formatted(date: .long, time: .omitted))")
        .accessibilityAction(named: "حذف") { vm.delete(entry) }
        .contextMenu {
            Button("حذف", role: .destructive) { vm.delete(entry) }
        }
    }

    private var emptyState: some View {
        let name = vm.child?.name ?? ""
        return VStack(spacing: 10) {
            Text(name.isEmpty ? "✨ أول كلمة بتنكتب هنا" : "✨ أول كلمة لـ\(name) بتنكتب هنا")
                .font(.headline)
            Text("لو قال أو أشار لشي جديد، اضغطي زر +")
                .font(.footnote).foregroundStyle(Theme.text2)
        }
        .multilineTextAlignment(.center)
        .frame(maxWidth: .infinity).padding(.top, 60)
        .accessibilityElement(children: .combine)
    }
}
