import Foundation
import SwiftData

@Model
final class Habit {
    @Attribute(.unique) var id: UUID
    var name: String
    var icon: String
    var colorHex: String
    var frequencyType: String
    var weeklyDays: [Int]
    var customTimesPerWeek: Int
    var targetValue: Int
    var unit: String
    var createdAt: Date
    var archivedAt: Date?
    var sortOrder: Int

    @Relationship(deleteRule: .cascade, inverse: \HabitEntry.habit)
    var entries: [HabitEntry] = []

    @Relationship(deleteRule: .cascade, inverse: \Reminder.habit)
    var reminders: [Reminder] = []

    init(
        name: String,
        icon: String = "drop.fill",
        colorHex: String = "#007AFF",
        frequency: HabitFrequency = .daily,
        targetValue: Int = 0,
        unit: String = ""
    ) {
        self.id = UUID()
        self.name = name
        self.icon = icon
        self.colorHex = colorHex
        self.frequencyType = frequency.type.rawValue
        self.weeklyDays = frequency.weeklyDays
        self.customTimesPerWeek = frequency.customTimesPerWeek
        self.targetValue = targetValue
        self.unit = unit
        self.createdAt = Date()
        self.sortOrder = 0
    }

    var isArchived: Bool { archivedAt != nil }

    var frequency: HabitFrequency {
        HabitFrequency(
            type: HabitFrequencyType(rawValue: frequencyType) ?? .daily,
            weeklyDays: weeklyDays,
            customTimesPerWeek: customTimesPerWeek
        )
    }

    func isScheduledOn(date: Date) -> Bool {
        frequency.isScheduledOn(date: date)
    }
}
