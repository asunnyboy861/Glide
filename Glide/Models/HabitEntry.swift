import Foundation
import SwiftData

@Model
final class HabitEntry {
    @Attribute(.unique) var id: UUID
    var habitID: UUID
    var date: Date
    var intensity: Int
    var note: String
    var mood: String
    var createdAt: Date

    var habit: Habit?

    init(habitID: UUID, date: Date, intensity: Int = 5, note: String = "", mood: String = "") {
        self.id = UUID()
        self.habitID = habitID
        self.date = Calendar.current.startOfDay(for: date)
        self.intensity = max(0, min(5, intensity))
        self.note = note
        self.mood = mood
        self.createdAt = Date()
    }
}
