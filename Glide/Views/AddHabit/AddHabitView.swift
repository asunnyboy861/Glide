import SwiftUI
import SwiftData

struct AddHabitView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @StateObject private var purchaseManager = PurchaseManager.shared

    @State private var name: String = ""
    @State private var selectedIcon: String = "drop.fill"
    @State private var selectedColor: String = "#007AFF"
    @State private var frequencyType: HabitFrequencyType = .daily
    @State private var weeklyDays: Set<Int> = [1, 2, 3, 4, 5]
    @State private var customTimesPerWeek: Int = 3
    @State private var targetValue: Int = 0
    @State private var unit: String = ""
    @State private var reminderEnabled: Bool = false
    @State private var reminderHour: Int = 8
    @State private var reminderMinute: Int = 0
    @State private var showCustomForm: Bool = false
    @State private var showError: Bool = false
    @State private var errorMessage: String = ""

    private let columns = [
        GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())
    ]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    if !showCustomForm {
                        templateSection
                    }

                    customSection
                }
                .padding(20)
            }
            .navigationTitle("New Habit")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Create") { createHabit() }
                        .fontWeight(.semibold)
                        .disabled(name.isEmpty)
                }
            }
            .alert("Cannot Add Habit", isPresented: $showError) {
                Button("OK", role: .cancel) {}
            } message: {
                Text(errorMessage)
            }
        }
    }

    private var templateSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Choose a Template")
                .font(.headline)
            LazyVGrid(columns: columns, spacing: 12) {
                ForEach(HabitTemplateStore.templates) { template in
                    Button {
                        applyTemplate(template)
                        showCustomForm = true
                    } label: {
                        VStack(spacing: 8) {
                            Image(systemName: template.icon)
                                .font(.title2)
                                .foregroundStyle(template.colorHex.toColor())
                                .frame(width: 36, height: 36)
                            Text(template.name)
                                .font(.caption)
                                .foregroundStyle(.primary)
                                .lineLimit(1)
                        }
                        .frame(maxWidth: .infinity, minHeight: 80)
                        .background(Color(.secondarySystemBackground))
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Template \(template.name)")
                    .accessibilityHint("Apply template and customize")
                }
            }
            Button {
                showCustomForm = true
            } label: {
                Label("Create Custom Habit", systemImage: "plus.circle")
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .background(Color(.tertiarySystemBackground))
                    .clipShape(RoundedRectangle(cornerRadius: 12))
            }
            .buttonStyle(.plain)
        }
    }

    private var customSection: some View {
        VStack(alignment: .leading, spacing: 20) {
            if showCustomForm {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Name")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    TextField("e.g., Practice Guitar", text: $name)
                        .textFieldStyle(.roundedBorder)
                }

                VStack(alignment: .leading, spacing: 8) {
                    Text("Icon")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    IconPickerRow(selectedIcon: $selectedIcon)
                }

                VStack(alignment: .leading, spacing: 8) {
                    Text("Color")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    ColorPickerRow(selectedColor: $selectedColor)
                }

                VStack(alignment: .leading, spacing: 8) {
                    Text("Frequency")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Picker("Frequency", selection: $frequencyType) {
                        Text("Daily").tag(HabitFrequencyType.daily)
                        Text("Specific Days").tag(HabitFrequencyType.weekly)
                        Text("X times per week").tag(HabitFrequencyType.custom)
                    }
                    .pickerStyle(.segmented)

                    if frequencyType == .weekly {
                        HStack {
                            ForEach(1...7, id: \.self) { day in
                                let dayNames = ["S", "M", "T", "W", "T", "F", "S"]
                                Button {
                                    if weeklyDays.contains(day) {
                                        weeklyDays.remove(day)
                                    } else {
                                        weeklyDays.insert(day)
                                    }
                                } label: {
                                    Text(dayNames[day - 1])
                                        .frame(width: 32, height: 32)
                                        .background(weeklyDays.contains(day) ? Color.accentColor : Color(.tertiarySystemBackground))
                                        .foregroundStyle(weeklyDays.contains(day) ? .white : .primary)
                                        .clipShape(Circle())
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    } else if frequencyType == .custom {
                        HStack {
                            Text("Times per week:")
                            Spacer()
                            Picker("", selection: $customTimesPerWeek) {
                                ForEach(1...7, id: \.self) { Text("\($0)").tag($0) }
                            }
                            .pickerStyle(.menu)
                        }
                    }
                }

                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text("Goal Tracking")
                        Spacer()
                        Toggle("", isOn: Binding(
                            get: { targetValue > 0 },
                            set: { targetValue = $0 ? 1 : 0 }
                        ))
                        .labelsHidden()
                    }
                    if targetValue > 0 {
                        HStack {
                            Stepper("Target: \(targetValue)", value: $targetValue, in: 1...999)
                            TextField("unit", text: $unit)
                                .textFieldStyle(.roundedBorder)
                                .frame(width: 100)
                        }
                    }
                }

                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text("Reminder")
                        Spacer()
                        Toggle("", isOn: $reminderEnabled)
                            .labelsHidden()
                    }
                    if reminderEnabled {
                        DatePicker("Time", selection: Binding(
                            get: {
                                Calendar.current.date(from: DateComponents(hour: reminderHour, minute: reminderMinute)) ?? Date()
                            },
                            set: {
                                let comps = Calendar.current.dateComponents([.hour, .minute], from: $0)
                                reminderHour = comps.hour ?? 8
                                reminderMinute = comps.minute ?? 0
                            }
                        ), displayedComponents: .hourAndMinute)
                    }
                }
            }
        }
    }

    private func applyTemplate(_ template: HabitTemplate) {
        name = template.name
        selectedIcon = template.icon
        selectedColor = template.colorHex
        frequencyType = template.frequency.type
        weeklyDays = Set(template.frequency.weeklyDays)
        customTimesPerWeek = template.frequency.customTimesPerWeek
        targetValue = template.targetValue
        unit = template.unit
    }

    private func createHabit() {
        let frequency = HabitFrequency(
            type: frequencyType,
            weeklyDays: frequencyType == .weekly ? Array(weeklyDays) : [],
            customTimesPerWeek: frequencyType == .custom ? customTimesPerWeek : 0
        )

        let reminders: [(hour: Int, minute: Int)] = reminderEnabled ? [(reminderHour, reminderMinute)] : []

        let vm = HabitViewModel(modelContext: modelContext, purchaseManager: purchaseManager)
        let success = vm.addHabit(
            name: name,
            icon: selectedIcon,
            colorHex: selectedColor,
            frequency: frequency,
            targetValue: targetValue,
            unit: unit,
            reminders: reminders
        )

        if success {
            dismiss()
        } else {
            errorMessage = "Free tier allows up to \(AppConfig.freeHabitLimit) habits. Upgrade to Glide Plus for unlimited habits."
            showError = true
        }
    }
}

struct IconPickerRow: View {
    @Binding var selectedIcon: String

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(HabitIconLibrary.icons, id: \.self) { icon in
                    Button {
                        HapticManager.shared.selection()
                        selectedIcon = icon
                    } label: {
                        Image(systemName: icon)
                            .font(.title3)
                            .frame(width: 40, height: 40)
                            .background(selectedIcon == icon ? Color.accentColor.opacity(0.2) : Color(.tertiarySystemBackground))
                            .foregroundStyle(selectedIcon == icon ? Color.accentColor : .primary)
                            .clipShape(RoundedRectangle(cornerRadius: 8))
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Icon \(icon)")
                    .accessibilityAddTraits(selectedIcon == icon ? .isSelected : [])
                }
            }
        }
    }
}

struct ColorPickerRow: View {
    @Binding var selectedColor: String

    var body: some View {
        HStack(spacing: 12) {
            ForEach(HabitPalette.colors, id: \.hex) { color in
                Button {
                    HapticManager.shared.selection()
                    selectedColor = color.hex
                } label: {
                    Circle()
                        .fill(color.hex.toColor())
                        .frame(width: 32, height: 32)
                        .overlay(
                            Circle().stroke(selectedColor == color.hex ? Color.primary : Color.clear, lineWidth: 2)
                        )
                }
                .buttonStyle(.plain)
                .accessibilityLabel(color.name)
                .accessibilityAddTraits(selectedColor == color.hex ? .isSelected : [])
            }
        }
    }
}
