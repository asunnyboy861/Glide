import SwiftUI

struct IntensityPickerView: View {
    let habit: Habit
    let onSave: (Int, String) -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var selectedIntensity: Int = 5
    @State private var note: String = ""

    private let intensities: [(Int, String, String)] = [
        (0, "Skip", "Not today"),
        (1, "1", "Barely"),
        (2, "2", "A little"),
        (3, "3", "Halfway"),
        (4, "4", "Mostly"),
        (5, "5", "Full")
    ]

    var body: some View {
        NavigationStack {
            VStack(spacing: 24) {
                VStack(spacing: 8) {
                    Image(systemName: habit.icon)
                        .font(.system(size: 40))
                        .foregroundStyle(habit.colorHex.toColor())
                    Text(habit.name)
                        .font(.title3.bold())
                    Text("How much did you do?")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                .padding(.top, 8)

                VStack(spacing: 12) {
                    HStack(spacing: 8) {
                        ForEach(intensities, id: \.0) { value, label, description in
                            Button {
                                HapticManager.shared.selection()
                                selectedIntensity = value
                            } label: {
                                VStack(spacing: 4) {
                                    Text(label)
                                        .font(.headline)
                                    Text(description)
                                        .font(.system(size: 10))
                                        .foregroundStyle(.secondary)
                                }
                                .frame(maxWidth: .infinity, minHeight: 60)
                                .background(
                                    selectedIntensity == value
                                    ? habit.colorHex.toColor().opacity(0.2)
                                    : Color(.tertiarySystemBackground)
                                )
                                .foregroundStyle(selectedIntensity == value ? habit.colorHex.toColor() : .primary)
                                .clipShape(RoundedRectangle(cornerRadius: 10))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 10)
                                        .stroke(selectedIntensity == value ? habit.colorHex.toColor() : Color.clear, lineWidth: 2)
                                )
                            }
                            .buttonStyle(.plain)
                            .accessibilityLabel("Intensity \(label). \(description)")
                            .accessibilityAddTraits(selectedIntensity == value ? .isSelected : [])
                        }
                    }

                    if selectedIntensity > 0 {
                        VStack(alignment: .leading, spacing: 6) {
                            Text("Note (optional)")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                            TextField("How did it feel?", text: $note, axis: .vertical)
                                .textFieldStyle(.roundedBorder)
                                .lineLimit(2...4)
                        }
                        .transition(.opacity)
                    }
                }

                Spacer()

                VStack(spacing: 12) {
                    Button {
                        onSave(selectedIntensity, note)
                        dismiss()
                    } label: {
                        Text("Save")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(habit.colorHex.toColor())
                            .foregroundStyle(.white)
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                    }
                    .buttonStyle(.plain)
                    .accessibilityHint("Save intensity \(selectedIntensity) of 5")

                    Button {
                        onSave(0, "Skipped")
                        dismiss()
                    } label: {
                        Text("Skip Today")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                    .buttonStyle(.plain)
                    .accessibilityHint("Skip today without breaking momentum")
                }
            }
            .padding(20)
            .presentationDetents([.medium])
            .navigationTitle("Check In")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}
