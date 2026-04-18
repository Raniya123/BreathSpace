import SwiftUI

struct PressableButtonStyle: PrimitiveButtonStyle {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func makeBody(configuration: Configuration) -> some View {
        PressableBody(configuration: configuration, reduceMotion: reduceMotion)
    }

    private struct PressableBody: View {
        let configuration: PrimitiveButtonStyleConfiguration
        let reduceMotion: Bool
        @GestureState private var isPressed = false

        var body: some View {
            configuration.label
                .scaleEffect(reduceMotion ? 1.0 : (isPressed ? 0.97 : 1.0))
                .opacity(reduceMotion && isPressed ? 0.88 : 1.0)
                .animation(.easeOut(duration: 0.15), value: isPressed)
                .simultaneousGesture(
                    DragGesture(minimumDistance: 0)
                        .updating($isPressed) { _, state, _ in
                            state = true
                        }
                        .onEnded { _ in
                            configuration.trigger()
                        }
                )
        }
    }
}
