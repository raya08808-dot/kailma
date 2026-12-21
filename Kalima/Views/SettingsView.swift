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
                    Text("الروتينات والتذكير").font(.headline)
                    ForEach(vm.settings) { setting in
                        RoutineRow(setting: setting) { await vm.update(setting) }
                    }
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
                ToolbarItem(placement: .confirmationAction) { Button("تم") { dismiss() } }
            }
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

