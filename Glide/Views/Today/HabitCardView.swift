import SwiftUI

struct HabitCardView: View {
    let habit: Habit
    let isCompleted: Bool
    let intensity: Int
    let momentumGrid: MomentumGrid?
    var isDimmed: Bool = false

    @State private var animateCheck = false

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 12) {
                ZStack {
                    Circle()
                        .fill(habit.colorHex.toColor().opacity(isCompleted ? 1.0 : 0.15))
                        .frame(width: 44, height: 44)
                        .scaleEffect(animateCheck ? 1.1 : 1.0)

                    Image(systemName: habit.icon)
                        .font(.system(size: 18, weight: .medium))
                        .foregroundStyle(isCompleted ? Color.white : habit.colorHex.toColor())
                }
                .animation(.spring(response: 0.3, dampingFraction: 0.6), value: isCompleted)

                VStack(alignment: .leading, spacing: 2) {
                    Text(habit.name)
                        .font(.body.weight(.medium))
                        .foregroundStyle(isDimmed ? .secondary : .primary)
                    if !habit.unit.isEmpty && habit.targetValue > 0 {
                        Text("Goal: \(habit.targetValue) \(habit.unit)")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    } else {
                        Text(habit.frequency.displayName)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }

                Spacer()

                if isCompleted {
                    if intensity > 0 && intensity < 5 {
                        Text("\(intensity)/5")
                            .font(.caption.bold())
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(habit.colorHex.toColor().opacity(0.15))
                            .foregroundStyle(habit.colorHex.toColor())
                            .clipShape(Capsule())
                    } else if intensity == 0 {
                        Text("Skipped")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    } else {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.title2)
                            .foregroundStyle(habit.colorHex.toColor())
                    }
                } else {
                    Image(systemName: "circle")
                        .font(.title2)
                        .foregroundStyle(.tertiary)
                }
            }

            if let grid = momentumGrid, let firstWeek = grid.grid.first, !firstWeek.isEmpty {
                MomentumThumbnail(grid: grid, habitColor: habit.colorHex.toColor())
            }
        }
        .padding(16)
        .background(Color(.secondarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .opacity(isDimmed ? 0.6 : 1.0)
        .accessibilityElement(children: .combine)
    }
}
