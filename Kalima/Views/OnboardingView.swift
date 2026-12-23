import SwiftUI
import SwiftData

/// 4 steps: welcome, how it works, about you, routines and reminder.
struct OnboardingView: View {
    @State private var vm: OnboardingViewModel
    @State private var step = 0
    @State private var isSaving = false

    init(context: ModelContext) {
        _vm = State(initialValue: OnboardingViewModel(context: context))
    }

    var body: some View {
        VStack(spacing: 0) {
            ZStack {
                switch step {
                case 0: welcome
                case 1: howItWorks
                case 2: aboutYou
                default: routines
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .transition(.opacity)

            if step > 0 { dots }

            Button(buttonTitle) { next() }
                .buttonStyle(PrimaryButtonStyle())
                .disabled(!canContinue)
                .opacity(canContinue ? 1 : 0.5)
                .padding(.horizontal, 20)
                .padding(.bottom, 20)
        }
        .background(Theme.background.ignoresSafeArea())
        .animation(.easeInOut(duration: 0.25), value: step)
        .overlay(alignment: .topLeading) {
            if step > 1 {
                Button { step -= 1 } label: {
                    Image(systemName: "chevron.left")
                        .font(.headline)
                        .foregroundStyle(Theme.mint)
                        .frame(width: 44, height: 44)
                }
                .padding(.leading, 8)
                .accessibilityLabel("رجوع")
            }
        }
    }

    // MARK: - Navigation

    private var buttonTitle: String { (step == 0 || step == 3) ? "ابدأ" : "التالي" }

    private var canContinue: Bool {
        switch step {
        case 2: return vm.canContinueAboutYou
        case 3: return vm.canSave && !isSaving
        default: return true
        }
    }

    private func next() {
        if step < 3 {
            step += 1
        } else {
            isSaving = true
            Task { await vm.save() }
        }
    }

    private var dots: some View {
        HStack(spacing: 8) {
            ForEach(1..<4) { i in
                Capsule()
                    .fill(i == step ? Theme.mint : Theme.border)
                    .frame(width: i == step ? 28 : 8, height: 8)
            }
        }
        .padding(.bottom, 16)
        .accessibilityHidden(true)
    }

    // MARK: - Step 1: welcome (same screen as the app-open welcome)

    private var welcome: some View { WelcomeView() }

    // MARK: - Step 2: how it works

    private var howItWorks: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                Text("كيف يشتغل Kalima؟").font(.largeTitle.bold())
                Text("ثلاث خطوات بسيطة").foregroundStyle(Theme.text2)
                    .padding(.bottom, 6)

                infoCard(emoji: "🗣️", title: "جملة كل يوم",
                         text: "نعطيك جملة قصيرة تقولينها لطفلك أثناء الروتين اليومي")
                infoCard(emoji: "📖", title: "سجّلي كلماته",
                         text: "كل كلمة أو إشارة جديدة تنحفظ مع تاريخها")
                infoCard(emoji: "📈", title: "شوفي تقدمه",
                         text: "رسم بياني وملخص تقدرين تشاركينه مع الأخصائي")

                Text("Kalima ما يشخّص الطفل. هو يساعدك تتدربين معه وتتابعين تقدمه.")
                    .font(.footnote).foregroundStyle(Theme.text2)
                    .padding().frame(maxWidth: .infinity, alignment: .leading).card()
            }
            .padding(20).padding(.top, 30)
        }
    }

    private func infoCard(emoji: String, title: String, text: String) -> some View {
        HStack(spacing: 14) {
            Text(emoji).font(.title)
                .frame(width: 56, height: 56)
                .background(Theme.surface2, in: RoundedRectangle(cornerRadius: 16))
            VStack(alignment: .leading, spacing: 4) {
                Text(title).font(.headline)
                Text(text).font(.footnote).foregroundStyle(Theme.text2)
            }
            Spacer(minLength: 0)
        }
        .padding().card()
        .accessibilityElement(children: .combine)
    }

    // MARK: - Step 3: about you

    private var aboutYou: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text("عرّفينا عليكم").font(.largeTitle.bold())
                Text("نحتاج معلومات بسيطة نخصص فيها التطبيق")
                    .foregroundStyle(Theme.text2).padding(.bottom, 6)

                TextField("اسمك", text: $vm.motherName)
                    .padding().card()
                TextField("اسم طفلك", text: $vm.childName)
                    .padding().card()
                DatePicker("تاريخ ميلاد طفلك", selection: $vm.birthDate,
                           in: ...Date(), displayedComponents: .date)
                    .padding().card()

                Text("نستخدم الاسم والعمر عشان نخصص التطبيق لكم. هذي مو أداة تشخيص.")
                    .font(.footnote).foregroundStyle(Theme.text2)
                    .padding().frame(maxWidth: .infinity, alignment: .leading).card()
            }
            .padding(20).padding(.top, 30)
        }
        .scrollDismissesKeyboard(.interactively)
    }

    // MARK: - Step 4: routines and reminder

    private var routines: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                Text("نجهّز أول أسبوع").font(.largeTitle.bold())
                Text("تقدرين تغيرينها بعدين").foregroundStyle(Theme.text2)
                    .padding(.bottom, 6)

                Text("أي روتين تبين نبدأ فيه؟").font(.subheadline).foregroundStyle(Theme.text2)
                ForEach(RoutineKind.allCases) { routine in
                    Button { vm.toggle(routine) } label: {
                        HStack {
                            Text("\(routine.emoji) \(routine.title)")
                            Spacer()
                            Image(systemName: vm.selectedRoutines.contains(routine)
                                  ? "checkmark.circle.fill" : "circle")
                                .foregroundStyle(vm.selectedRoutines.contains(routine) ? Theme.mint : Theme.text2)
                        }
                        .padding().card()
                    }
                    .buttonStyle(.plain)
                }

                Text("متى نذكّرك؟").font(.subheadline).foregroundStyle(Theme.text2)
                    .padding(.top, 6)
                Toggle("🔔 تذكير يومي", isOn: $vm.remindersOn)
                    .padding().card()
                if vm.remindersOn {
                    DatePicker("الوقت", selection: $vm.reminderTime, displayedComponents: .hourAndMinute)
                        .padding().card()
                }
            }
            .padding(20).padding(.top, 30)
        }
    }
}
