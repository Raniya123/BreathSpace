import SwiftUI

struct ContentView: View {
    @AppStorage("isOnboardingComplete") private var isOnboardingComplete = false
    @AppStorage("isGuestUser") private var isGuestUser = false
    @AppStorage("userName") private var userName = ""
    @State private var showOnboarding = false

    var body: some View {
        Group {
            if !isOnboardingComplete {
                SplashView {
                    showOnboarding = true
                }
                .fullScreenCover(isPresented: $showOnboarding) {
                    OnboardingView()
                }
            } else if isGuestUser || !userName.isEmpty {
                HomeView()
            } else {
                LoginView()
            }
        }
        .background(Color(.systemBackground))
    }
}
