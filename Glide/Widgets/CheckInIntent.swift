import AppIntents
import Foundation
import SwiftData
import WidgetKit

struct CheckInIntent: AppIntent {
    static let title: LocalizedStringResource = "Check In Habit"
    static let description = IntentDescription("Mark a habit as completed for today.")

    @Parameter(title: "Habit")
    var habit: HabitEntity

    init() {}

    init(habit: HabitEntity) {
        self.habit = habit
    }

    func perform() async throws -> some IntentResult {
        let context = ModelContext(AppConfig.sharedContainer)
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        let tomorrow = calendar.date(byAdding: .day, value: 1, to: today)!

        let habitID = habit.id
        let existingDescriptor = FetchDescriptor<HabitEntry>(
            predicate: #Predicate { $0.habitID == habitID && $0.date >= today && $0.date < tomorrow }
        )
        if let existing = try? context.fetch(existingDescriptor).first {
            context.delete(existing)
        }

        let entry = HabitEntry(habitID: habitID, date: today, intensity: 5)
        context.insert(entry)
        try? context.save()

        WidgetCenter.shared.reloadAllTimelines()
        return .result()
    }
}

struct HabitEntity: AppEntity {
    static var defaultQuery = HabitQuery()

    static var typeDisplayRepresentation: TypeDisplayRepresentation {
        TypeDisplayRepresentation(name: "Habit")
    }

    var id: UUID
    var name: String
    var icon: String
    var colorHex: String

    var displayRepresentation: DisplayRepresentation {
        DisplayRepresentation(title: "\(name)")
    }
}

struct HabitQuery: EntityQuery {
    func entities(for identifiers: [UUID]) async throws -> [HabitEntity] {
        let context = ModelContext(AppConfig.sharedContainer)
        let descriptor = FetchDescriptor<Habit>(
            predicate: #Predicate { identifiers.contains($0.id) && $0.archivedAt == nil }
        )
        let habits = (try? context.fetch(descriptor)) ?? []
        return habits.map { HabitEntity(id: $0.id, name: $0.name, icon: $0.icon, colorHex: $0.colorHex) }
    }

    func suggestedEntities() async throws -> [HabitEntity] {
        let context = ModelContext(AppConfig.sharedContainer)
        let descriptor = FetchDescriptor<Habit>(
            predicate: #Predicate { $0.archivedAt == nil },
            sortBy: [SortDescriptor(\.sortOrder)]
        )
        let habits = (try? context.fetch(descriptor)) ?? []
        return habits.map { HabitEntity(id: $0.id, name: $0.name, icon: $0.icon, colorHex: $0.colorHex) }
    }
}

extension AppConfig {
    static var sharedContainer: ModelContainer {
        let container: ModelContainer
        do {
            container = try ModelContainer(
                for: Habit.self, HabitEntry.self, Reminder.self,
                configurations: ModelConfiguration(groupContainer: .identifier(appGroup))
            )
        } catch {
            container = try! ModelContainer(
                for: Habit.self, HabitEntry.self, Reminder.self
            )
        }
        return container
    }
}
