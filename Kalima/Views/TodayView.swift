import SwiftUI
import SwiftData

struct TodayView: View {
    private let context: ModelContext
    @State private var vm: TodayViewModel
    @State private var showSettings = false

    init(context: ModelContext) {
        self.context = context
        _vm = State(initialValue: TodayViewModel(context: context))
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    header
                    phraseCard
                    Label(vm.phrase.hint, systemImage: "lightbulb")
                        .font(.footnote)
                        .foregroundStyle(Theme.text2)
                    doneButton
                }
                .padding(20)
            }
            .background(Theme.background)
            .toolbar(.hidden, for: .navigationBar)
            .sheet(isPresented: $showSettings, onDismiss: { vm.refresh() }) {
                SettingsView(context: context)
            }
            .fullScreenCover(isPresented: $vm.showCelebration) {
                CelebrationView(childName: vm.child?.name ?? "")
            }
            .onAppear { vm.refresh() }
        }
    }

    private var header: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text("\(vm.greeting)").font(.title.bold())
                Text("اليوم مع \(vm.child?.name ?? "")")
                    .font(.subheadline).foregroundStyle(Theme.text2)
            }
            Spacer()
            Button { showSettings = true } label: {
                Image(systemName: "gearshape")
                    .font(.title3)
                    .foregroundStyle(Theme.mint)
                    .frame(width: 44, height: 44)
                    .background(Theme.surface, in: Circle())
                    .overlay(Circle().stroke(Theme.border))
            }
            .accessibilityLabel("الإعدادات")
        }
    }

    private var phraseCard: some View {
        VStack(spacing: 14) {
            Text("\(vm.routine.emoji) \(vm.routine.title)")
                .font(.footnote.bold())
                .padding(.horizontal, 12).padding(.vertical, 6)
                .background(Theme.surface2, in: Capsule())
                .foregroundStyle(Theme.mint)
            Text("«\(vm.phrase.text)»")
                .font(.system(size: 32, weight: .bold))
                .multilineTextAlignment(.center)
            ForEach(Array(vm.phrase.steps.enumerated()), id: \.offset) { index, step in
                HStack(spacing: 12) {
                    Text("\(index + 1)")
                        .font(.footnote.bold())
                        .foregroundStyle(Theme.background)
                        .frame(width: 26, height: 26)
                        .background(Theme.mint, in: Circle())
                    Text(step).font(.callout)
                    Spacer()
                }
                .padding(12)
                .background(Theme.background, in: RoundedRectangle(cornerRadius: 14))
            }
        }
        .card()
        .accessibilityElement(children: .combine)
    }

    private var doneButton: some View {
        Button { vm.markDone() } label: {
            Label(vm.isDoneToday ? "تم اليوم" : "سوّيته", systemImage: "checkmark")
        }
        .buttonStyle(PrimaryButtonStyle())
        .disabled(vm.isDoneToday)
        .opacity(vm.isDoneToday ? 0.5 : 1)
    }
}

struct CelebrationView: View {
    let childName: String
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(spacing: 20) {
            Spacer()
            Text("😄").font(.system(size: 120))
            Text("أحسنتم! 🎉").font(.largeTitle.bold()).foregroundStyle(Theme.mint)
            Text("سارة و\(childName) سوّوها اليوم\nكل محاولة تُحسب")
                .multilineTextAlignment(.center)
                .foregroundStyle(Theme.text2)
            Spacer()
            Button("تمام") { dismiss() }.buttonStyle(PrimaryButtonStyle())
        }
        .padding(24)
        .background(Theme.background.ignoresSafeArea())
    }
}
