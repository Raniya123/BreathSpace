import SwiftUI

struct MoodChipView: View {
    var title: String
    var isSelected: Bool
    var action: () -> Void
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.subheadline)
                .fontDesign(.rounded)
                .foregroundStyle(.primary)
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .frame(maxWidth: .infinity)
                .background(
                    Capsule()
                        .fill(isSelected ? Color.teal.opacity(0.25) : Color.teal.opacity(0.1))
                )
                .overlay(
                    Capsule()
                        .stroke(isSelected ? Color.teal : Color.teal.opacity(0.3), lineWidth: 1)
                )
                .scaleEffect(isSelected && !reduceMotion ? 1.05 : 1.0)
        }
        .buttonStyle(.plain)
        .animation(.spring(duration: 0.3), value: isSelected)
    }
}
