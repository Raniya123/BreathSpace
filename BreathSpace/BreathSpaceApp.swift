import SwiftUI
import SwiftData

@main
struct BreathSpaceApp: App {
    @AppStorage("isGuestUser") private var isGuestUser = false

    var body: some Scene {
        WindowGroup {
            ContentView()
                .preferredColorScheme(.light)
                .fontDesign(.rounded)
        }
        .modelContainer(sharedModelContainer)
    }

    private var sharedModelContainer: ModelContainer {
        let schema = Schema([MoodEntry.self])
        let config: ModelConfiguration

        if isGuestUser {
            config = ModelConfiguration("GuestBreathSpace", schema: schema, cloudKitDatabase: .none)
        } else {
            config = ModelConfiguration("BreathSpace", schema: schema)
        }

        do {
            return try ModelContainer(for: schema, configurations: [config])
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }
}
