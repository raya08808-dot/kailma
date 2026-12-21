import SwiftUI
import SwiftData

struct OnboardingView: View {
    @State private var vm: OnboardingViewModel
    @State private var isSaving = false

    init(context: ModelContext) {
        _vm = State(initialValue: OnboardingViewModel(context: context))
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                Text("عرّفينا عليكم").font(.largeTitle.bold())
                Text("نحتاج معلومات بسيطة تخصص فيها التطبيق")
                    .foregroundStyle(Theme.text2)

                TextField("اسم طفلك", text: $vm.childName)
                    .padding().card()

                DatePicker("تاريخ ميلاد طفلك", selection: $vm.birthDate,
                           in: ...Date(), displayedComponents: .date)
                    .padding().card()

                Text("أي روتين تبين تبدأ فيه؟").font(.headline)
                ForEach(RoutineKind.allCases) { routine in
                    Button { vm.toggle(routine) } label: {
                        HStack {
                            Text("\(routine.emoji) \(routine.title)")
                            Spacer()
                            Image(systemName: vm.selectedRoutines.contains(routine)
                                  ? "checkmark.circle.fill" : "circle")
                        }
                        .padding().card()
                    }
                    .buttonStyle(.plain)
                }

                Button("ابدأ") {
                    isSaving = true
                    Task { await vm.save() }
                }
                .buttonStyle(PrimaryButtonStyle())
                .disabled(!vm.canSave || isSaving)
                .opacity(vm.canSave ? 1 : 0.5)
            }
            .padding(20)
        }
        .scrollDismissesKeyboard(.interactively)
    }
}
