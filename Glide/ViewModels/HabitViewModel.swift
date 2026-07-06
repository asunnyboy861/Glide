import Foundation
import SwiftUI
import SwiftData
import Combine

@MainActor
@Observable
final class HabitViewModel {
    var habits: [Habit] = []
    var todayEntries: [UUID: HabitEntry] = [:]
    var momentumGrids: [UUID: MomentumGrid] = [:]
    var purchaseManager: PurchaseManager
    var showPaywall: Bool = false
    var yesterdayBackfillHabits: [Habit] = []

    private let modelContext: ModelContext
    private var cancellables = Set<AnyCancellable>()

    init(modelContext: ModelContext, purchaseManager: PurchaseManager = .shared) {
        self.modelContext = modelContext
        self.purchaseManager = purchaseManager
        purchaseManager.$isPro
            .receive(on: RunLoop.main)
            .sink { [weak self] _ in
                Task { @MainActor [weak self] in self?.refreshAfterPurchaseChange() }
            }
            .store(in: &cancellables)
        loadData()
    }

    var activeHabits: [Habit] {
        habits.filter { $0.archivedAt == nil }.sorted { $0.sortOrder < $1.sortOrder }
    }

    var archivedHabits: [Habit] {
        habits.filter { $0.archivedAt != nil }.sorted { ($0.archivedAt ?? Date()) > ($1.archivedAt ?? Date()) }
    }

    var todayProgress: Double {
        let scheduled = activeHabits.filter { $0.isScheduledOn(date: Date()) }
        guard !scheduled.isEmpty else { return 0 }
        let completed = scheduled.filter { todayEntries[$0.id]?.intensity ?? 0 > 0 }
        return Double(completed.count) / Double(scheduled.count)
    }

    var completedTodayCount: Int {
        activeHabits.filter { todayEntries[$0.id]?.intensity ?? 0 > 0 }.count
    }

    var scheduledTodayCount: Int {
        activeHabits.filter { $0.isScheduledOn(date: Date()) }.count
    }

    func canAddHabit() -> Bool {
        purchaseManager.isPro || activeHabits.count < AppConfig.freeHabitLimit
    }

    func loadData() {
        let fetchDescriptor = FetchDescriptor<Habit>(
            sortBy: [SortDescriptor(\.sortOrder)]
        )
        habits = (try? modelContext.fetch(fetchDescriptor)) ?? []
        loadTodayEntries()
        loadMomentumGrids()
        loadYesterdayBackfill()
    }

    func refreshAfterPurchaseChange() {
        if purchaseManager.isPro { showPaywall = false }
    }

    private func loadTodayEntries() {
        let calendar = Calendar.current
        let todayStart = calendar.startOfDay(for: Date())
        let todayEnd = calendar.date(byAdding: .day, value: 1, to: todayStart)!

        let fetchDescriptor = FetchDescriptor<HabitEntry>(
            predicate: #Predicate { $0.date >= todayStart && $0.date < todayEnd }
        )
        let entries = (try? modelContext.fetch(fetchDescriptor)) ?? []
        todayEntries = Dictionary(entries.map { ($0.habitID, $0) }, uniquingKeysWith: { _, last in last })
    }

    private func loadYesterdayBackfill() {
        let calendar = Calendar.current
        let yesterdayStart = calendar.date(byAdding: .day, value: -1, to: calendar.startOfDay(for: Date()))!
        let yesterdayEnd = calendar.date(byAdding: .day, value: 0, to: calendar.startOfDay(for: Date()))!

        let fetchDescriptor = FetchDescriptor<HabitEntry>(
            predicate: #Predicate { $0.date >= yesterdayStart && $0.date < yesterdayEnd }
        )
        let yesterdayEntries = (try? modelContext.fetch(fetchDescriptor)) ?? []
        let habitsWithEntry = Set(yesterdayEntries.map { $0.habitID })
        yesterdayBackfillHabits = activeHabits.filter { habit in
            habit.isScheduledOn(date: yesterdayStart) && !habitsWithEntry.contains(habit.id)
        }
    }

    private func loadMomentumGrids() {
        for habit in habits {
            let grid = MomentumCalculator.buildGrid(habit: habit, entries: habit.entries)
            momentumGrids[habit.id] = grid
        }
    }

    func toggleCheckIn(habit: Habit) {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())

        if let existingEntry = todayEntries[habit.id] {
            modelContext.delete(existingEntry)
            todayEntries.removeValue(forKey: habit.id)
        } else {
            let entry = HabitEntry(habitID: habit.id, date: today, intensity: 5)
            modelContext.insert(entry)
            todayEntries[habit.id] = entry
        }

        try? modelContext.save()
        loadMomentumGrids()
        HapticManager.shared.medium()
    }

    func checkInWithIntensity(habit: Habit, intensity: Int, note: String = "") {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())

        let entry = HabitEntry(habitID: habit.id, date: today, intensity: intensity, note: note)

        if let existing = todayEntries[habit.id] {
            modelContext.delete(existing)
        }

        modelContext.insert(entry)
        todayEntries[habit.id] = entry
        try? modelContext.save()
        loadMomentumGrids()
        HapticManager.shared.success()
    }

    func skipToday(habit: Habit) {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())

        let entry = HabitEntry(habitID: habit.id, date: today, intensity: 0, note: "Skipped")

        if let existing = todayEntries[habit.id] {
            modelContext.delete(existing)
        }

        modelContext.insert(entry)
        todayEntries[habit.id] = entry
        try? modelContext.save()
        loadMomentumGrids()
        HapticManager.shared.light()
    }

    func backfillYesterday(habit: Habit, intensity: Int = 5) {
        let calendar = Calendar.current
        let yesterday = calendar.date(byAdding: .day, value: -1, to: calendar.startOfDay(for: Date()))!

        let entry = HabitEntry(habitID: habit.id, date: yesterday, intensity: intensity, note: "Backfilled")
        modelContext.insert(entry)
        try? modelContext.save()
        loadMomentumGrids()
        loadYesterdayBackfill()
        HapticManager.shared.medium()
    }

    func dismissYesterdayBackfill() {
        yesterdayBackfillHabits = []
    }

    func addHabit(name: String, icon: String, colorHex: String, frequency: HabitFrequency, targetValue: Int = 0, unit: String = "", reminders: [(hour: Int, minute: Int)] = []) -> Bool {
        guard canAddHabit() else {
            showPaywall = true
            return false
        }

        let habit = Habit(name: name, icon: icon, colorHex: colorHex, frequency: frequency, targetValue: targetValue, unit: unit)
        habit.sortOrder = (habits.last?.sortOrder ?? 0) + 1
        modelContext.insert(habit)

        for reminder in reminders {
            let r = Reminder(habitID: habit.id, hour: reminder.hour, minute: reminder.minute)
            r.habit = habit
            modelContext.insert(r)
        }

        try? modelContext.save()
        loadData()

        Task {
            await ReminderManager.shared.schedule(for: habit)
        }
        return true
    }

    func updateHabit(_ habit: Habit, name: String, icon: String, colorHex: String, frequency: HabitFrequency, targetValue: Int, unit: String) {
        habit.name = name
        habit.icon = icon
        habit.colorHex = colorHex
        habit.frequencyType = frequency.type.rawValue
        habit.weeklyDays = frequency.weeklyDays
        habit.customTimesPerWeek = frequency.customTimesPerWeek
        habit.targetValue = targetValue
        habit.unit = unit
        try? modelContext.save()
        loadMomentumGrids()
        Task { await ReminderManager.shared.schedule(for: habit) }
    }

    func deleteHabit(_ habit: Habit) {
        ReminderManager.shared.cancel(for: habit)
        modelContext.delete(habit)
        try? modelContext.save()
        loadData()
        HapticManager.shared.heavy()
    }

    func archiveHabit(_ habit: Habit) {
        habit.archivedAt = Date()
        try? modelContext.save()
        loadData()
        ReminderManager.shared.cancel(for: habit)
    }

    func unarchiveHabit(_ habit: Habit) {
        habit.archivedAt = nil
        try? modelContext.save()
        loadData()
    }

    func moveHabit(from source: IndexSet, to destination: Int) {
        var sorted = activeHabits
        sorted.move(fromOffsets: source, toOffset: destination)
        for (index, habit) in sorted.enumerated() {
            habit.sortOrder = index
        }
        try? modelContext.save()
        loadData()
    }

    func entryForToday(habit: Habit) -> HabitEntry? {
        todayEntries[habit.id]
    }

    func isCompletedToday(habit: Habit) -> Bool {
        (todayEntries[habit.id]?.intensity ?? 0) > 0
    }
}
