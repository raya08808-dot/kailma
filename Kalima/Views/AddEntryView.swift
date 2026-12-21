import SwiftUI
import SwiftData

struct AddEntryView: View {
    @State private var vm: AddEntryViewModel
    @Environment(\.dismiss) private var dismiss
    let onSaved: (String) -> Void

    init(context: ModelContext, child: Child?, onSaved: @escaping (String) -> Void) {
        _vm = State(initialValue: AddEntryViewModel(context: context, child: child))
        self.onSaved = onSaved
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Picker("", selection: $vm.kind) {
                        Text("كلمة").tag(EntryKind.word)
                        Text("إشارة").tag(EntryKind.gesture)
                    }
                    .pickerStyle(.segmented)

                    if vm.kind == .word { wordForm } else { gestureForm }

                    DatePicker("التاريخ", selection: $vm.date, in: ...Date(), displayedComponents: .date)
                        .padding().card()

                    Button(vm.saveTitle) {
                        if let text = vm.save() { onSaved(text); dismiss() }
                    }
                    .buttonStyle(PrimaryButtonStyle())
                    .disabled(!vm.canSave)
                    .opacity(vm.canSave ? 1 : 0.5)
                }
                .padding(20)
            }
            .background(Theme.background)
            .navigationTitle(vm.kind == .word ? "كلمة جديدة" : "إشارة جديدة")
            .navigationBarTitleDisplayMode(.inline)
            .presentationBackground(Theme.background)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("إلغاء") { dismiss() } }
            }
        }
    }

    private var wordForm: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("وش قال طفلك؟").font(.footnote).foregroundStyle(Theme.text2)
            TextField("الكلمة", text: $vm.wordText)
                .font(.title.bold())
                .padding().card()
        }
    }

    private var gestureForm: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("وش سوّى طفلك؟").font(.footnote).foregroundStyle(Theme.text2)
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 10), count: 3), spacing: 10) {
                ForEach(GesturePreset.allCases) { g in
                    Button {
                        vm.selectedGesture = g; vm.customGesture = ""
                    } label: {
                        VStack(spacing: 4) {
                            Text(g.emoji).font(.largeTitle)
                            Text(g.rawValue).font(.caption)
                        }
                        .frame(maxWidth: .infinity).padding(.vertical, 12)
                        .background(vm.selectedGesture == g ? Theme.surface2 : Theme.surface,
                                    in: RoundedRectangle(cornerRadius: 18))
                        .overlay(RoundedRectangle(cornerRadius: 18)
                            .stroke(vm.selectedGesture == g ? Theme.mint : Theme.border, lineWidth: 2))
                    }
                    .buttonStyle(.plain)
                }
            }
            TextField("أو اكتبي إشارة ثانية…", text: $vm.customGesture)
                .padding().card()
        }
    }
}

#Preview {
    let container = try! ModelContainer(
        for: Child.self,
        configurations: ModelConfiguration(isStoredInMemoryOnly: true)
    )

    AddEntryView(
        context: container.mainContext,
        child: nil,
        onSaved: { _ in }
    )
}
