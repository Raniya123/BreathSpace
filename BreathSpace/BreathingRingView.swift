import SwiftUI

struct BreathingRingView: View {
    enum Phase: String {
        case idle = "Tap to begin"
        case inhale = "Inhale"
        case hold = "Hold"
        case exhale = "Exhale"
    }

    var onSessionFinished: (Int) -> Void

    @State private var isSessionActive = false
    @State private var phase: Phase = .idle
    @State private var countdown = 0
    @State private var scale: CGFloat = 0.92
    @State private var breathingTask: Task<Void, Never>?
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        VStack(spacing: 14) {
            ZStack {
                ring(size: 220, opacity: 0.2)
                ring(size: 176, opacity: 0.4)
                ring(size: 138, opacity: 0.8)

                Text(isSessionActive ? "\(countdown)" : "Breathe")
                    .font(.largeTitle.weight(.semibold))
                    .fontDesign(.rounded)
                    .foregroundStyle(.teal)
            }
            .contentShape(Circle())
            .onTapGesture {
                if !isSessionActive {
                    startSession()
                }
            }

            Text(phase.rawValue)
                .font(.headline)
                .fontDesign(.rounded)
                .foregroundStyle(.secondary)

            if isSessionActive {
                Button("Stop") {
                    stopSession()
                }
                .buttonStyle(.borderedProminent)
                .buttonStyle(PressableButtonStyle())
                .tint(.teal)
                .controlSize(.large)
            }
        }
        .onAppear {
            startIdleAnimation()
        }
        .onDisappear {
            breathingTask?.cancel()
        }
    }

    private func ring(size: CGFloat, opacity: Double) -> some View {
        Circle()
            .stroke(Color.teal.opacity(opacity), lineWidth: 4)
            .frame(width: size, height: size)
            .scaleEffect(scale)
    }

    private func startIdleAnimation() {
        guard !isSessionActive else { return }
        animateScale(to: 1.06, duration: 3.0, autoreverses: true)
    }

    private func startSession() {
        isSessionActive = true
        breathingTask?.cancel()
        breathingTask = Task {
            let cycleTotal = 19
            var elapsed = 0

            while !Task.isCancelled && isSessionActive {
                await runPhase(.inhale, seconds: 4, targetScale: 1.08)
                elapsed += 4
                guard !Task.isCancelled && isSessionActive else { break }
                await runPhase(.hold, seconds: 7, targetScale: 1.08)
                elapsed += 7
                guard !Task.isCancelled && isSessionActive else { break }
                await runPhase(.exhale, seconds: 8, targetScale: 0.92)
                elapsed += 8

                onSessionFinished(cycleTotal)
                stopSession()
            }

            if elapsed == 0 {
                stopSession()
            }
        }
    }

    @MainActor
    private func stopSession() {
        breathingTask?.cancel()
        isSessionActive = false
        phase = .idle
        countdown = 0
        startIdleAnimation()
    }

    private func runPhase(_ nextPhase: Phase, seconds: Int, targetScale: CGFloat) async {
        await MainActor.run {
            phase = nextPhase
            animateScale(to: targetScale, duration: Double(seconds), autoreverses: false)
            countdown = seconds
        }

        for second in stride(from: seconds, through: 1, by: -1) {
            await MainActor.run {
                countdown = second
            }
            try? await Task.sleep(for: .seconds(1))
            if Task.isCancelled { return }
        }
    }

    @MainActor
    private func animateScale(to value: CGFloat, duration: Double, autoreverses: Bool) {
        if reduceMotion {
            withAnimation(.easeInOut(duration: 0.25)) {
                scale = value
            }
        } else {
            withAnimation(.easeInOut(duration: duration).repeatForever(autoreverses: autoreverses)) {
                scale = value
            }
        }
    }
}
