import SwiftUI
import SwiftData

struct SettingsView: View {
    @State private var vm: SettingsViewModel
    @Environment(\.dismiss) private var dismiss

    init(context: ModelContext) {
        _vm = State(initialValue: SettingsViewModel(context: context))
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 12) {
                    if let child = vm.child {
                        ProfileSection(child: child)
                        LevelSection(child: child)
                    }

                    Text("الروتينات والتذكير").font(.headline).padding(.top, 8)
                        .accessibilityAddTraits(.isHeader)
                    ForEach(vm.settings) { setting in
                        RoutineRow(setting: setting) { await vm.update(setting) }
                    }
                    NavigationLink {
                        ContentInfoView()
                    } label: {
                        HStack {
                            Label("المحتوى والسلامة والمراجع", systemImage: "book.closed")
                            Spacer()
                            Image(systemName: "chevron.left").font(.footnote).foregroundStyle(Theme.text2)
                                .accessibilityHidden(true)
                        }
                        .padding().card()
                    }
                    .buttonStyle(.plain)
                    .padding(.top, 8)

                    Text("البيانات تُحفظ في iCloud الخاص بك فقط.")
                        .font(.footnote).foregroundStyle(Theme.text2).padding(.top, 8)
                }
                .padding(20)
            }
            .background(Theme.background)
            .navigationTitle("الإعدادات")
            .navigationBarTitleDisplayMode(.inline)
            .presentationBackground(Theme.background)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("تم") { vm.saveProfile(); dismiss() }
                        .disabled(!vm.profileIsValid)
                }
            }
        }
    }
}

/// Lets the mother fix a misspelled name or the birth date.
private struct ProfileSection: View {
    @Bindable var child: Child

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("معلوماتكم").font(.headline)
                .accessibilityAddTraits(.isHeader)
            VStack(alignment: .leading, spacing: 4) {
                Text("اسمك").font(.footnote).foregroundStyle(Theme.text2)
                    .accessibilityHidden(true)
                TextField("اسمك", text: $child.motherName)
            }
            .padding().card()
            VStack(alignment: .leading, spacing: 4) {
                Text("اسم طفلك").font(.footnote).foregroundStyle(Theme.text2)
                    .accessibilityHidden(true)
                TextField("اسم طفلك", text: $child.name)
            }
            .padding().card()
            DatePicker("تاريخ ميلاد طفلك", selection: $child.birthDate,
                       in: ...Date(), displayedComponents: .date)
                .padding().card()
        }
    }
}

/// Lets the mother change the communication level that decides which phrases she sees.
private struct LevelSection: View {
    @Bindable var child: Child

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("مستوى التواصل").font(.headline).padding(.top, 8)
                .accessibilityAddTraits(.isHeader)
            ForEach(CommunicationLevel.allCases) { level in
                let selected = child.level == level
                Button { child.level = level } label: {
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
            Text("المستوى وصفي ويتغير مع الوقت. الجمل تتغير حسبه.")
                .font(.footnote).foregroundStyle(Theme.text2)
        }
    }
}

private struct RoutineRow: View {
    @Bindable var setting: RoutineSetting
    let onChange: () async -> Void

    private var time: Binding<Date> {
        Binding(
            get: {
                Calendar.current.date(from: DateComponents(hour: setting.reminderHour,
                                                           minute: setting.reminderMinute)) ?? Date()
            },
            set: {
                let c = Calendar.current.dateComponents([.hour, .minute], from: $0)
                setting.reminderHour = c.hour ?? 8
                setting.reminderMinute = c.minute ?? 0
            })
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Toggle("\(setting.routine.emoji) \(setting.routine.title)", isOn: $setting.isEnabled)
            if setting.isEnabled {
                Toggle("تذكير يومي", isOn: $setting.remindersOn)
                if setting.remindersOn {
                    DatePicker("الوقت", selection: time, displayedComponents: .hourAndMinute)
                }
            }
        }
        .padding().card()
        .onChange(of: setting.isEnabled) { _, _ in Task { await onChange() } }
        .onChange(of: setting.remindersOn) { _, _ in Task { await onChange() } }
        .onChange(of: setting.reminderHour) { _, _ in Task { await onChange() } }
        .onChange(of: setting.reminderMinute) { _, _ in Task { await onChange() } }
    }
}
