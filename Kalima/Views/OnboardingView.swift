import SwiftUI
import SwiftData

/// 5 steps: welcome, how it works, about you, how your child communicates, routines and reminder.
struct OnboardingView: View {
    @State private var vm: OnboardingViewModel
    @State private var step = 0
    @State private var isSaving = false

    private let lastStep = 4

    init(context: ModelContext) {
        _vm = State(initialValue: OnboardingViewModel(context: context))
    }

    var body: some View {
        ZStack {
            switch step {
            case 0: welcome
            case 1: howItWorks
            case 2: aboutYou
            case 3: communication
            default: routines
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .clipped()
        .background(Theme.background.ignoresSafeArea())
        .safeAreaInset(edge: .bottom, spacing: 0) { bottomBar }
        .animation(.easeInOut(duration: 0.25), value: step)
        .onChange(of: step) { _, _ in
            UIAccessibility.post(notification: .screenChanged, argument: nil)
        }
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

    // MARK: - Bottom bar (dots + main button)

    private var bottomBar: some View {
        VStack(spacing: 0) {
            if step > 0 { dots }

            Button { next() } label: {
                Text(buttonTitle)
            }
            .buttonStyle(PrimaryButtonStyle())
            .contentShape(Capsule())
            .disabled(!canContinue)
            .opacity(canContinue ? 1 : 0.5)
            .padding(.horizontal, 20)
            .padding(.bottom, 20)
        }
        .background(Theme.background)
    }

    // MARK: - Navigation

    private var buttonTitle: String { (step == 0 || step == lastStep) ? "ابدأ" : "التالي" }

    private var canContinue: Bool {
        switch step {
        case 2: return vm.canContinueAboutYou
        case lastStep: return vm.canSave && !isSaving
        default: return true
        }
    }

    private func next() {
        if step < lastStep {
            step += 1
        } else {
            isSaving = true
            Task { await vm.save() }
        }
    }

    private var dots: some View {
        HStack(spacing: 8) {
            ForEach(1..<(lastStep + 1), id: \.self) { i in
                Capsule()
                    .fill(i == step ? Theme.mint : Theme.border)
                    .frame(width: i == step ? 28 : 8, height: 8)
            }
        }
        .padding(.top, 8)
        .padding(.bottom, 16)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("الخطوة \(step) من \(lastStep)")
    }

    // MARK: - Step 1: welcome (same screen as the app-open welcome)

    private var welcome: some View { WelcomeView() }

    // MARK: - Step 2: how it works

    private var howItWorks: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                Text("كيف يشتغل Kalima؟").font(.largeTitle.bold())
                    .accessibilityAddTraits(.isHeader)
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
                .accessibilityHidden(true)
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
                    .accessibilityAddTraits(.isHeader)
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

    // MARK: - Step 4: how your child communicates

    private var communication: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text("كيف يتواصل \(vm.childName.isEmpty ? "طفلك" : vm.childName)؟")
                    .font(.largeTitle.bold())
                    .accessibilityAddTraits(.isHeader)
                Text("أسئلة بسيطة نختار منها جمل تناسبه")
                    .foregroundStyle(Theme.text2).padding(.bottom, 6)

                frequencyQuestion("هل يفهم طلبًا بسيطًا؟ (مثل: جيبي الكوب)",
                                  selection: $vm.understanding)
                frequencyQuestion("هل يختار بين شيئين؟ (مثل: عصير أو ماء)",
                                  selection: $vm.choosing)

                VStack(alignment: .leading, spacing: 8) {
                    Text("كيف يطلب احتياجه غالبًا؟ (تقدرين تختارين أكثر من واحد)")
                        .font(.subheadline.bold())
                    ForEach(CommunicationMeans.allCases) { item in
                        option(item.title, selected: vm.means.contains(item)) { vm.toggle(item) }
                    }
                }

                VStack(alignment: .leading, spacing: 8) {
                    Text("المستوى المناسب للبداية").font(.subheadline.bold())
                    ForEach(CommunicationLevel.allCases) { level in
                        levelRow(level)
                    }
                }
                .padding(.top, 4)

                Text("هذي أسئلة وصفية تساعدنا نختار الجمل. ما هي اختبار ولا تشخيص، وتقدرين تغيرين المستوى بعدين من الإعدادات.")
                    .font(.footnote).foregroundStyle(Theme.text2)
                    .padding().frame(maxWidth: .infinity, alignment: .leading).card()
            }
            .padding(20).padding(.top, 30)
        }
    }

    private func frequencyQuestion(_ question: String, selection: Binding<Frequency>) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(question).font(.subheadline.bold())
            ForEach(Frequency.allCases) { f in
                option(f.title, selected: selection.wrappedValue == f) { selection.wrappedValue = f }
            }
        }
    }

    private func option(_ title: String, selected: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack {
                Text(title)
                Spacer()
                Image(systemName: selected ? "checkmark.circle.fill" : "circle")
                    .foregroundStyle(selected ? Theme.mint : Theme.text2)
                    .accessibilityHidden(true)
            }
            .padding().card()
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(selected ? .isSelected : [])
    }

    private func levelRow(_ level: CommunicationLevel) -> some View {
        let selected = vm.level == level
        return Button { vm.chosenLevel = level } label: {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(level.title).font(.headline)
                    Text(level.subtitle).font(.footnote).foregroundStyle(Theme.text2)
                }
                Spacer()
                Image(systemName: selected ? "checkmark.circle.fill" : "circle")
                    .foregroundStyle(selected ? Theme.mint : Theme.text2)
                    .accessibilityHidden(true)
            }
            .padding().card()
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(selected ? .isSelected : [])
    }

    // MARK: - Step 5: routines and reminder

    private var routines: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                Text("نجهّز أول أسبوع").font(.largeTitle.bold())
                    .accessibilityAddTraits(.isHeader)
                Text("تقدرين تغيرينها بعدين").foregroundStyle(Theme.text2)
                    .padding(.bottom, 6)

                Text("أي روتين تبين نبدأ فيه؟").font(.subheadline).foregroundStyle(Theme.text2)
                ForEach(RoutineKind.allCases) { routine in
                    let selected = vm.selectedRoutines.contains(routine)
                    Button { vm.toggle(routine) } label: {
                        HStack {
                            Text("\(routine.emoji) \(routine.title)")
                            Spacer()
                            Image(systemName: selected ? "checkmark.circle.fill" : "circle")
                                .foregroundStyle(selected ? Theme.mint : Theme.text2)
                                .accessibilityHidden(true)
                        }
                        .padding().card()
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(routine.title)
                    .accessibilityAddTraits(selected ? .isSelected : [])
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
