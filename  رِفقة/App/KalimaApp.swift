import SwiftUI
import SwiftData

@main
struct KalimaApp: App {
    /// SwiftData + CloudKit. Needs the iCloud capability (CloudKit) enabled in Xcode.
    let container: ModelContainer = {
        let schema = Schema([Child.self, WordEntry.self, DayCompletion.self, RoutineSetting.self])
        let config = ModelConfiguration(schema: schema, cloudKitDatabase: .automatic)
        do {
            return try ModelContainer(for: schema, configurations: [config])
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }()

    init() { Appearance.apply() }

    var body: some Scene {
        WindowGroup {
            RootView()
                .preferredColorScheme(.dark)
        }
        .modelContainer(container)
    }
}
