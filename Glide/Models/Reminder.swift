import Foundation
import SwiftData

@Model
final class Reminder {
    @Attribute(.unique) var id: UUID
    var habitID: UUID
    var hour: Int
    var minute: Int
    var label: String
    var isEnabled: Bool

    var habit: Habit?

    init(habitID: UUID, hour: Int, minute: Int, label: String = "") {
        self.id = UUID()
        self.habitID = habitID
        self.hour = max(0, min(23, hour))
        self.minute = max(0, min(59, minute))
        self.label = label
        self.isEnabled = true
    }

    var dateComponents: DateComponents {
        DateComponents(hour: hour, minute: minute)
    }

    var formattedTime: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "h:mm a"
        let components = DateComponents(hour: hour, minute: minute)
        let date = Calendar.current.date(from: components) ?? Date()
        return formatter.string(from: date)
    }
}
