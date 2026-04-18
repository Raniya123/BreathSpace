import SwiftUI

struct SplashView: View {
    var onFinished: () -> Void
    @State private var isBreathing = false

    var body: some View {
        VStack(spacing: 20) {
            Spacer()

            ZStack {
                Circle()
                    .stroke(Color.teal.opacity(0.2), lineWidth: 3)
                    .frame(width: 170, height: 170)
                    .scaleEffect(isBreathing ? 1.08 : 0.92)
                    .animation(breathAnimation.delay(0.6), value: isBreathing)

                Circle()
                    .stroke(Color.teal.opacity(0.4), lineWidth: 3)
                    .frame(width: 138, height: 138)
                    .scaleEffect(isBreathing ? 1.08 : 0.92)
                    .animation(breathAnimation.delay(0.3), value: isBreathing)

                Circle()
                    .stroke(Color.teal.opacity(0.8), lineWidth: 3)
                    .frame(width: 108, height: 108)
                    .scaleEffect(isBreathing ? 1.08 : 0.92)
                    .animation(breathAnimation, value: isBreathing)
            }

            Text("BreathSpace")
                .font(.title2.weight(.semibold))
                .fontDesign(.rounded)
                .foregroundStyle(.teal)

            Spacer()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(.systemBackground))
        .onAppear {
            withAnimation(breathAnimation) {
                isBreathing = true
            }
            Task {
                try? await Task.sleep(for: .seconds(2.5))
                if !Task.isCancelled {
                    onFinished()
                }
            }
        }
    }

    private var breathAnimation: Animation {
        .easeInOut(duration: 2.4).repeatForever(autoreverses: true)
    }
}
