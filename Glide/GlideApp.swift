import SwiftUI
import SwiftData

@main
struct GlideApp: App {
    let container: ModelContainer

    init() {
        do {
            container = try ModelContainer(
                for: Habit.self, HabitEntry.self, Reminder.self,
                configurations: ModelConfiguration(
                    groupContainer: .identifier(AppConfig.appGroup),
                    cloudKitDatabase: .private(AppConfig.cloudKitContainer)
                )
            )
        } catch {
            do {
                container = try ModelContainer(
                    for: Habit.self, HabitEntry.self, Reminder.self,
                    configurations: ModelConfiguration(
                        groupContainer: .identifier(AppConfig.appGroup)
                    )
                )
            } catch {
                fatalError("Failed to create ModelContainer: \(error)")
            }
        }
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
                .modelContainer(container)
                .onAppear {
                    BiometricLock.shared.lockIfEnabled()
                }
        }
    }
}
