import SwiftUI
import SwiftData

struct HabitDetailView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @StateObject private var purchaseManager = PurchaseManager.shared
    let habit: Habit

    @State private var showingEdit = false
    @State private var showingIntensityPicker = false
    @State private var showingDeleteConfirm = false
    @State private var momentumGrid: MomentumGrid?
    @State private var todayEntry: HabitEntry?

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    headerCard
                    if let grid = momentumGrid {
                        MomentumGridView(grid: grid, habitColor: habit.colorHex.toColor())
                            .padding(.horizontal)
                    }
                    if let grid = momentumGrid {
                        statsRow(grid: grid)
                    }
                    actionsSection
                }
                .padding(.vertical, 16)
            }
            .navigationTitle(habit.name)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Menu {
                        Button {
                            showingEdit = true
                        } label: {
                            Label("Edit", systemImage: "pencil")
                        }
                        Button(role: .destructive) {
                            showingDeleteConfirm = true
                        } label: {
                            Label("Delete", systemImage: "trash")
                        }
                        Button {
                            archiveHabit()
                        } label: {
                            Label("Archive", systemImage: "archivebox")
                        }
                    } label: {
                        Image(systemName: "ellipsis")
                    }
                }
            }
            .sheet(isPresented: $showingEdit) {
                EditHabitView(habit: habit)
            }
            .sheet(isPresented: $showingIntensityPicker) {
                IntensityPickerView(habit: habit) { intensity, note in
                    saveIntensity(intensity, note: note)
                }
            }
            .confirmationDialog("Delete this habit?", isPresented: $showingDeleteConfirm) {
                Button("Delete", role: .destructive) {
                    deleteHabit()
                }
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("All check-in history will be permanently removed.")
            }
            .onAppear { loadData() }
        }
    }

    private var headerCard: some View {
        VStack(spacing: 16) {
            ZStack {
                Circle()
                    .fill(habit.colorHex.toColor().opacity(0.2))
                    .frame(width: 80, height: 80)
                Image(systemName: habit.icon)
                    .font(.system(size: 32))
                    .foregroundStyle(habit.colorHex.toColor())
            }

            VStack(spacing: 4) {
                Text(habit.name)
                    .font(.title2.bold())
                if !habit.unit.isEmpty && habit.targetValue > 0 {
                    Text("Goal: \(habit.targetValue) \(habit.unit)")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                } else {
                    Text(habit.frequency.displayName)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
            }

            Button {
                showingIntensityPicker = true
            } label: {
                Text(todayEntry?.intensity ?? 0 > 0 ? "Update Check-in" : "Check In Today")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(habit.colorHex.toColor())
                    .foregroundStyle(.white)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
            }
            .buttonStyle(.plain)
            .accessibilityHint("Set today's check-in intensity")
        }
        .padding(20)
        .background(Color(.secondarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .padding(.horizontal, 16)
    }

    private func statsRow(grid: MomentumGrid) -> some View {
        HStack(spacing: 12) {
            StatCard(title: "Total", value: "\(grid.totalCompletions)", subtitle: "entries", color: habit.colorHex.toColor())
            StatCard(title: "Momentum", value: "\(grid.momentumScore)%", subtitle: "last 28 days", color: habit.colorHex.toColor())
            StatCard(title: "Best", value: "\(grid.bestMomentum)", subtitle: "day run", color: habit.colorHex.toColor())
        }
        .padding(.horizontal, 16)
    }

    private var actionsSection: some View {
        VStack(spacing: 8) {
            Button {
                showingIntensityPicker = true
            } label: {
                Label("Set Intensity", systemImage: "slider.horizontal.3")
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .background(Color(.tertiarySystemBackground))
                    .clipShape(RoundedRectangle(cornerRadius: 12))
            }
            .buttonStyle(.plain)

            Button(role: .destructive) {
                skipToday()
            } label: {
                Label("Skip Today", systemImage: "xmark.circle")
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .background(Color(.tertiarySystemBackground))
                    .clipShape(RoundedRectangle(cornerRadius: 12))
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 16)
    }

    private func loadData() {
        momentumGrid = MomentumCalculator.buildGrid(habit: habit, entries: habit.entries)
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        todayEntry = habit.entries.first { $0.date == today }
    }

    private func saveIntensity(_ intensity: Int, note: String) {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())

        if let existing = todayEntry {
            modelContext.delete(existing)
        }

        let entry = HabitEntry(habitID: habit.id, date: today, intensity: intensity, note: note)
        modelContext.insert(entry)
        try? modelContext.save()
        HapticManager.shared.success()
        loadData()
    }

    private func skipToday() {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())

        if let existing = todayEntry {
            modelContext.delete(existing)
        }

        let entry = HabitEntry(habitID: habit.id, date: today, intensity: 0, note: "Skipped")
        modelContext.insert(entry)
        try? modelContext.save()
        HapticManager.shared.light()
        loadData()
    }

    private func deleteHabit() {
        let vm = HabitViewModel(modelContext: modelContext, purchaseManager: purchaseManager)
        vm.deleteHabit(habit)
        dismiss()
    }

    private func archiveHabit() {
        let vm = HabitViewModel(modelContext: modelContext, purchaseManager: purchaseManager)
        vm.archiveHabit(habit)
        dismiss()
    }
}

struct StatCard: View {
    let title: String
    let value: String
    let subtitle: String
    let color: Color

    var body: some View {
        VStack(spacing: 4) {
            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
            Text(value)
                .font(.title2.bold())
                .foregroundStyle(color)
            Text(subtitle)
                .font(.caption2)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .background(Color(.secondarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}

struct EditHabitView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @StateObject private var purchaseManager = PurchaseManager.shared
    let habit: Habit

    @State private var name: String = ""
    @State private var selectedIcon: String = "drop.fill"
    @State private var selectedColor: String = "#007AFF"
    @State private var frequencyType: HabitFrequencyType = .daily
    @State private var weeklyDays: Set<Int> = []
    @State private var customTimesPerWeek: Int = 3
    @State private var targetValue: Int = 0
    @State private var unit: String = ""

    var body: some View {
        NavigationStack {
            Form {
                Section("Name") {
                    TextField("Habit name", text: $name)
                }
                Section("Icon") {
                    IconPickerRow(selectedIcon: $selectedIcon)
                }
                Section("Color") {
                    ColorPickerRow(selectedColor: $selectedColor)
                }
                Section("Frequency") {
                    Picker("Type", selection: $frequencyType) {
                        Text("Daily").tag(HabitFrequencyType.daily)
                        Text("Specific Days").tag(HabitFrequencyType.weekly)
                        Text("X times per week").tag(HabitFrequencyType.custom)
                    }
                    if frequencyType == .weekly {
                        HStack {
                            ForEach(1...7, id: \.self) { day in
                                let dayNames = ["S", "M", "T", "W", "T", "F", "S"]
                                Button {
                                    if weeklyDays.contains(day) { weeklyDays.remove(day) } else { weeklyDays.insert(day) }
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
                        Picker("Times per week", selection: $customTimesPerWeek) {
                            ForEach(1...7, id: \.self) { Text("\($0)").tag($0) }
                        }
                    }
                }
                Section("Goal") {
                    Toggle("Has Goal", isOn: Binding(
                        get: { targetValue > 0 },
                        set: { targetValue = $0 ? 1 : 0 }
                    ))
                    if targetValue > 0 {
                        Stepper("Target: \(targetValue)", value: $targetValue, in: 1...999)
                        TextField("Unit", text: $unit)
                    }
                }
            }
            .navigationTitle("Edit Habit")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Save") { saveHabit() }
                        .fontWeight(.semibold)
                }
            }
            .onAppear { loadHabit() }
        }
    }

    private func loadHabit() {
        name = habit.name
        selectedIcon = habit.icon
        selectedColor = habit.colorHex
        frequencyType = HabitFrequencyType(rawValue: habit.frequencyType) ?? .daily
        weeklyDays = Set(habit.weeklyDays)
        customTimesPerWeek = habit.customTimesPerWeek
        targetValue = habit.targetValue
        unit = habit.unit
    }

    private func saveHabit() {
        let frequency = HabitFrequency(
            type: frequencyType,
            weeklyDays: frequencyType == .weekly ? Array(weeklyDays) : [],
            customTimesPerWeek: frequencyType == .custom ? customTimesPerWeek : 0
        )
        let vm = HabitViewModel(modelContext: modelContext, purchaseManager: purchaseManager)
        vm.updateHabit(habit, name: name, icon: selectedIcon, colorHex: selectedColor, frequency: frequency, targetValue: targetValue, unit: unit)
        dismiss()
    }
}
