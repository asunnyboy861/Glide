import Foundation

enum HabitFrequencyType: String, Codable, CaseIterable {
    case daily
    case weekly
    case custom
}

struct HabitFrequency: Codable, Hashable {
    var type: HabitFrequencyType
    var weeklyDays: [Int]
    var customTimesPerWeek: Int

    static let daily = HabitFrequency(type: .daily, weeklyDays: [], customTimesPerWeek: 0)
    static let weeklyAllWeek = HabitFrequency(type: .weekly, weeklyDays: [1, 2, 3, 4, 5, 6, 7], customTimesPerWeek: 0)

    static func weekly(days: [Int]) -> HabitFrequency {
        HabitFrequency(type: .weekly, weeklyDays: days, customTimesPerWeek: 0)
    }

    var displayName: String {
        switch type {
        case .daily: return "Every day"
        case .weekly:
            if weeklyDays.count == 7 { return "Every day" }
            if weeklyDays.isEmpty { return "No days" }
            let names = ["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"]
            return weeklyDays.sorted().compactMap { names[safe: $0 - 1] }.joined(separator: ", ")
        case .custom:
            return "\(customTimesPerWeek)x per week"
        }
    }

    func isScheduledOn(date: Date) -> Bool {
        let calendar = Calendar.current
        let weekday = calendar.component(.weekday, from: date)
        switch type {
        case .daily: return true
        case .weekly: return weeklyDays.contains(weekday)
        case .custom:
            return weekday <= customTimesPerWeek
        }
    }
}

extension Array where Element == String {
    subscript(safe index: Int) -> String? {
        indices.contains(index) ? self[index] : nil
    }
}
