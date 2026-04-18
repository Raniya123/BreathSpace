import SwiftUI

struct OnboardingView: View {
    @AppStorage("isOnboardingComplete") private var isOnboardingComplete = false
    @State private var page = 0

    private let pages: [(symbol: String, title: String, body: String)] = [
        ("wind", "Breathe through the noise", "Guided sessions that adapt to how you feel."),
        ("chart.line.uptrend.xyaxis", "Watch your calm grow", "Mood history and streaks stored privately on-device."),
        ("lock.shield.fill", "No account needed", "Jump in as a guest, or sign in to sync with iCloud.")
    ]

    var body: some View {
        VStack(spacing: 20) {
            HStack(spacing: 8) {
                ForEach(0..<pages.count, id: \.self) { index in
                    Capsule()
                        .fill(index == page ? Color.teal : Color.teal.opacity(0.25))
                        .frame(width: index == page ? 22 : 10, height: 6)
                }
            }
            .padding(.top, 12)
            .animation(.spring(duration: 0.3), value: page)

            TabView(selection: $page) {
                ForEach(Array(pages.enumerated()), id: \.offset) { index, item in
                    VStack(spacing: 18) {
                        Spacer()
                        Circle()
                            .fill(Color.teal.opacity(0.12))
                            .frame(width: 72, height: 72)
                            .overlay {
                                Image(systemName: item.symbol)
                                    .font(.system(size: 28))
                                    .foregroundStyle(.teal)
                            }

                        Text(item.title)
                            .font(.title3.weight(.semibold))
                            .fontDesign(.rounded)
                            .foregroundStyle(Color.primary)

                        Text(item.body)
                            .font(.subheadline)
                            .fontDesign(.rounded)
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 32)

                        Spacer()

                        Button(index == pages.count - 1 ? "Get started" : "Next") {
                            if index == pages.count - 1 {
                                isOnboardingComplete = true
                            } else {
                                page += 1
                            }
                        }
                        .buttonStyle(.borderedProminent)
                        .tint(.teal)
                        .buttonStyle(PressableButtonStyle())
                        .controlSize(.large)
                        .frame(maxWidth: .infinity)
                        .padding(.horizontal, 24)

                        Button("Skip") {
                            isOnboardingComplete = true
                        }
                        .foregroundStyle(Color.teal.opacity(0.6))
                        .fontDesign(.rounded)
                        .padding(.bottom, 30)
                    }
                    .tag(index)
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
        }
        .background(Color(.systemBackground))
    }
}
