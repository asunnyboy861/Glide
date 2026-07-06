import Foundation
import UserNotifications
import SwiftData

@MainActor
final class ReminderManager {
    static let shared = ReminderManager()
    private init() {}

    enum Action: String {
        case checkIn = "CHECK_IN"
        case skipToday = "SKIP_TODAY"
        case snooze = "SNOOZE"
    }

    func requestPermission() async -> Bool {
        let granted = await withCheckedContinuation { continuation in
            UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { granted, _ in
                continuation.resume(returning: granted)
            }
        }
        return granted
    }

    func schedule(for habit: Habit) async {
        guard !habit.reminders.isEmpty else { return }
        let center = UNUserNotificationCenter.current()
        center.removePendingNotificationRequests(withIdentifiers: [habit.id.uuidString])
        for reminder in habit.reminders where reminder.isEnabled {
            let content = UNMutableNotificationContent()
            content.title = habit.name
            content.body = "Tap to check in or skip today."
            content.sound = .default
            content.categoryIdentifier = "HABIT_REMINDER"
            content.userInfo = ["habitID": habit.id.uuidString]
            content.interruptionLevel = .timeSensitive

            let trigger = UNCalendarNotificationTrigger(dateMatching: reminder.dateComponents, repeats: true)
            let request = UNNotificationRequest(
                identifier: "\(habit.id.uuidString)-\(reminder.id.uuidString)",
                content: content,
                trigger: trigger
            )
            try? await center.add(request)
        }
    }

    func cancel(for habit: Habit) {
        let center = UNUserNotificationCenter.current()
        center.getPendingNotificationRequests { requests in
            let ids = requests.filter { $0.content.userInfo["habitID"] as? String == habit.id.uuidString }
                .map { $0.identifier }
            center.removePendingNotificationRequests(withIdentifiers: ids)
        }
    }

    func registerCategories() {
        let checkInAction = UNNotificationAction(
            identifier: Action.checkIn.rawValue,
            title: "Check In",
            options: [.authenticationRequired]
        )
        let skipAction = UNNotificationAction(
            identifier: Action.skipToday.rawValue,
            title: "Skip Today",
            options: []
        )
        let snoozeAction = UNNotificationAction(
            identifier: Action.snooze.rawValue,
            title: "Snooze 15 min",
            options: []
        )
        let category = UNNotificationCategory(
            identifier: "HABIT_REMINDER",
            actions: [checkInAction, skipAction, snoozeAction],
            intentIdentifiers: [],
            options: []
        )
        UNUserNotificationCenter.current().setNotificationCategories([category])
    }

    func handleNotificationAction(identifier: String, habitID: UUID, modelContext: ModelContext) {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())

        let existing = try? modelContext.fetch(FetchDescriptor<HabitEntry>(
            predicate: #Predicate { $0.habitID == habitID && $0.date == today }
        ))

        if let existingEntry = existing?.first {
            modelContext.delete(existingEntry)
        }

        switch identifier {
        case Action.checkIn.rawValue:
            let entry = HabitEntry(habitID: habitID, date: today, intensity: 5)
            modelContext.insert(entry)
        case Action.skipToday.rawValue:
            let entry = HabitEntry(habitID: habitID, date: today, intensity: 0, note: "Skipped")
            modelContext.insert(entry)
        case Action.snooze.rawValue:
            scheduleSnooze(for: habitID)
        default:
            break
        }

        try? modelContext.save()
    }

    private func scheduleSnooze(for habitID: UUID) {
        let content = UNMutableNotificationContent()
        content.title = "Glide"
        content.body = "Time to check in."
        content.sound = .default
        content.categoryIdentifier = "HABIT_REMINDER"
        content.userInfo = ["habitID": habitID.uuidString]

        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 15 * 60, repeats: false)
        let request = UNNotificationRequest(
            identifier: "snooze-\(habitID.uuidString)-\(UUID().uuidString)",
            content: content,
            trigger: trigger
        )
        Task { try? await UNUserNotificationCenter.current().add(request) }
    }
}
