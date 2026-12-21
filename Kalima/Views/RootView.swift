import SwiftUI
import SwiftData

struct RootView: View {
    @Environment(\.modelContext) private var context
    @Query private var children: [Child]
    @State private var showWelcome = true

    var body: some View {
        ZStack {
            Group {
                if children.isEmpty {
                    OnboardingView(context: context)
                } else {
                    MainTabView(context: context)
                }
            }
            if showWelcome {
                WelcomeView()
                    .transition(.opacity)
                    .zIndex(1)
            }
        }
        .background(Theme.background.ignoresSafeArea())
        .tint(Theme.mint)
        .task {
            try? await Task.sleep(for: .seconds(3))
            withAnimation(.easeOut(duration: 0.4)) { showWelcome = false }
        }
    }
}

struct MainTabView: View {
    let context: ModelContext
    var body: some View {
        TabView {
            TodayView(context: context)
                .tabItem { Label("اليوم", systemImage: "house.fill") }
            JournalView(context: context)
                .tabItem { Label("الكلمات", systemImage: "book.fill") }
            KalimaProgressView(context: context)
                .tabItem { Label("التقدم", systemImage: "chart.line.uptrend.xyaxis") }
        }
    }
}
