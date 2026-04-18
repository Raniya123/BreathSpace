import SwiftUI
import SwiftData

struct SettingsView: View {
    @AppStorage("isGuestUser") private var isGuestUser = false
    @AppStorage("isOnboardingComplete") private var isOnboardingComplete = false
    @AppStorage("userName") private var userName = ""

    @Environment(\.modelContext) private var modelContext
    @Query private var entries: [MoodEntry]

    @State private var notificationsEnabled = true
    @State private var hapticsEnabled = true

    var body: some View {
        NavigationStack {
            Form {
                Section("Preferences") {
                    Toggle("Notifications", isOn: $notificationsEnabled)
                    Toggle("Haptics", isOn: $hapticsEnabled)
                }

                Section("Account") {
                    HStack {
                        Text("Status")
                        Spacer()
                        Text(isGuestUser ? "Guest" : (userName.isEmpty ? "Signed in" : userName))
                            .foregroundStyle(.secondary)
                    }
                }

                Section {
                    Button(isGuestUser ? "Clear guest data" : "Sign out") {
                        for entry in entries {
                            modelContext.delete(entry)
                        }
                        userName = ""
                        isGuestUser = false
                        isOnboardingComplete = false
                    }
                    .foregroundStyle(.red)
                }
            }
            .navigationTitle("Settings")
            .tint(.teal)
            .fontDesign(.rounded)
        }
    }
}
