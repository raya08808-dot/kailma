import SwiftUI
import SwiftData

struct TodayView: View {
    private let context: ModelContext
    @State private var vm: TodayViewModel
    @State private var showSettings = false
    @ScaledMetric(relativeTo: .footnote) private var badge: CGFloat = 26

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
                    Label(PhraseLibrary.noResponse, systemImage: "lightbulb")
                        .font(.footnote)
                        .foregroundStyle(Theme.text2)
                    doneButton
                    Text("«\(PhraseLibrary.philosophy)»")
                        .font(.footnote)
                        .multilineTextAlignment(.center)
                        .foregroundStyle(Theme.text2)
                        .padding(.top, 8)
                }
                .padding(20)
            }
            .background(Theme.background)
            .toolbar(.hidden, for: .navigationBar)
            .sheet(isPresented: $showSettings, onDismiss: { vm.refresh() }) {
                SettingsView(context: context)
            }
            .fullScreenCover(isPresented: $vm.showCelebration) {
                CelebrationView(childName: vm.child?.name ?? "") {
                    vm.nextActivity()
                }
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
            .accessibilityElement(children: .combine)
            .accessibilityAddTraits(.isHeader)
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
                .accessibilityLabel("الروتين: \(vm.routine.title)")
            Text(vm.card.emoji)
                .font(.system(size: 72))
                .accessibilityHidden(true)
            Text("هدف اليوم: \(vm.card.goal)")
                .font(.subheadline)
                .foregroundStyle(Theme.text2)
            Text("اختاري الأقرب لمستوى طفلك")
                .font(.footnote.bold())
                .foregroundStyle(Theme.mint)
            ForEach(Array(vm.card.bank.enumerated()), id: \.offset) { index, item in
                HStack(spacing: 12) {
                    Text("\(index + 1)")
                        .font(.footnote.bold())
                        .foregroundStyle(Theme.background)
                        .frame(width: badge, height: badge)
                        .background(Theme.mint, in: Circle())
                    Text("«\(item)»").font(.title3.bold())
                    Spacer()
                }
                .padding(12)
                .background(Theme.background, in: RoundedRectangle(cornerRadius: 14))
                .accessibilityElement(children: .combine)
                .accessibilityLabel("الاقتراح \(index + 1): \(item)")
            }
            VStack(alignment: .leading, spacing: 6) {
                Text("كيف تتفاعلين").font(.footnote.bold()).foregroundStyle(Theme.mint)
                Text(vm.card.guidance).font(.callout)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(12)
            .background(Theme.surface2, in: RoundedRectangle(cornerRadius: 14))
            .accessibilityElement(children: .combine)
        }
        .card()
        .accessibilityElement(children: .contain)
    }

    private var doneButton: some View {
        VStack(spacing: 12) {
            Button { vm.markDone() } label: {
                Label(vm.isDoneToday ? "تم اليوم" : "سوّيته", systemImage: "checkmark")
            }
            .buttonStyle(PrimaryButtonStyle())
            .disabled(vm.isDoneToday)
            .opacity(vm.isDoneToday ? 0.5 : 1)
            .accessibilityHint(vm.isDoneToday ? "" : "يسجل أنكم سويتم نشاط اليوم")

            if vm.isDoneToday {
                Button { vm.nextActivity() } label: {
                    Label("نشاط ثاني", systemImage: "arrow.triangle.2.circlepath")
                        .font(.headline)
                        .frame(maxWidth: .infinity, minHeight: 52)
                        .foregroundStyle(Theme.mint)
                        .overlay(Capsule().stroke(Theme.mint, lineWidth: 1.5))
                }
                .accessibilityHint("يعرض بطاقة ثانية لليوم")
            }
        }
    }
}

struct CelebrationView: View {
    let childName: String
    let onAnotherActivity: () -> Void
    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var appeared = false
    @State private var wiggle = false

    var body: some View {
        ZStack {
            Theme.background.ignoresSafeArea()
            if !reduceMotion {
                ConfettiView()
                    .ignoresSafeArea()
                    .allowsHitTesting(false)
                    .accessibilityHidden(true)
            }

            VStack(spacing: 20) {
                Spacer()
                Text("😄")
                    .font(.system(size: 120))
                    .scaleEffect(appeared ? 1 : 0.2)
                    .rotationEffect(.degrees(reduceMotion ? 0 : (wiggle ? 8 : -8)))
                    .animation(.spring(response: 0.6, dampingFraction: 0.45), value: appeared)
                    .animation(.easeInOut(duration: 0.5).repeatForever(autoreverses: true), value: wiggle)
                    .accessibilityHidden(true)
                Text("أحسنتم! 🎉")
                    .font(.largeTitle.bold())
                    .foregroundStyle(Theme.mint)
                    .opacity(appeared ? 1 : 0)
                    .offset(y: appeared ? 0 : 20)
                    .animation(.easeOut(duration: 0.5).delay(0.25), value: appeared)
                    .accessibilityAddTraits(.isHeader)
                Text("أنتِ و\(childName) سوّيتوها اليوم\nكل محاولة تُحسب")
                    .multilineTextAlignment(.center)
                    .foregroundStyle(Theme.text2)
                    .opacity(appeared ? 1 : 0)
                    .animation(.easeOut(duration: 0.5).delay(0.45), value: appeared)
                Spacer()

                Button("تمام") { dismiss() }
                    .buttonStyle(PrimaryButtonStyle())

                Button {
                    onAnotherActivity()
                    dismiss()
                } label: {
                    Label("نشاط ثاني", systemImage: "arrow.triangle.2.circlepath")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .foregroundStyle(Theme.mint)
                        .overlay(Capsule().stroke(Theme.mint, lineWidth: 1.5))
                }
            }
            .padding(24)
        }
        .onAppear {
            appeared = true
            wiggle = !reduceMotion
            UINotificationFeedbackGenerator().notificationOccurred(.success)
            UIAccessibility.post(notification: .announcement,
                                 argument: "أحسنتم! أنتِ و\(childName) سوّيتوها اليوم")
        }
    }
}

/// Falling confetti. Pure SwiftUI, no assets.
private struct ConfettiView: View {
    private struct Piece: Identifiable {
        let id = UUID()
        let x: CGFloat          // 0...1 across the screen
        let size: CGFloat
        let color: Color
        let delay: Double
        let duration: Double
        let spin: Double
    }

    private let pieces: [Piece] = {
        let colors: [Color] = [Theme.mint, Theme.coral, Theme.sun, .white.opacity(0.85)]
        return (0..<36).map { _ in
            Piece(x: .random(in: 0...1),
                  size: .random(in: 7...13),
                  color: colors.randomElement()!,
                  delay: .random(in: 0...1.8),
                  duration: .random(in: 2.2...3.8),
                  spin: .random(in: 180...540))
        }
    }()

    @State private var fall = false

    var body: some View {
        GeometryReader { geo in
            ForEach(pieces) { p in
                RoundedRectangle(cornerRadius: 2)
                    .fill(p.color)
                    .frame(width: p.size, height: p.size * 1.6)
                    .rotationEffect(.degrees(fall ? p.spin : 0))
                    .position(x: p.x * geo.size.width,
                              y: fall ? geo.size.height + 40 : -40)
                    .animation(.linear(duration: p.duration).delay(p.delay).repeatForever(autoreverses: false),
                               value: fall)
            }
        }
        .onAppear { fall = true }
    }
}
