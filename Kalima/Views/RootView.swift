import SwiftUI
import SwiftData

struct RootView: View {
    @Environment(\.modelContext) private var context
    @Query private var children: [Child]

    var body: some View {
        Group {
            if children.isEmpty {
                OnboardingView(context: context)
            } else {
                MainTabView(context: context)
            }
        }
        .background(Theme.background.ignoresSafeArea())
        .tint(Theme.mint)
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
