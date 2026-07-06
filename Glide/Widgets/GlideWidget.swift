import WidgetKit
import SwiftUI

struct GlideWidget: Widget {
    let kind: String = "GlideWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: GlideWidgetProvider()) { entry in
            GlideWidgetEntryView(entry: entry)
                .containerBackgroundForWidget()
        }
        .configurationDisplayName("Glide Today")
        .description("Today's habits and momentum at a glance.")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}

struct GlideWidgetProvider: TimelineProvider {
    func placeholder(in context: Context) -> GlideWidgetEntry {
        GlideWidgetEntry(date: Date(), habits: [], completedCount: 0, scheduledCount: 0, topHabitName: nil, topHabitColor: .accentColor)
    }

    func getSnapshot(in context: Context, completion: @escaping (GlideWidgetEntry) -> Void) {
        completion(placeholder(in: context))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<GlideWidgetEntry>) -> Void) {
        let nextUpdate = Calendar.current.date(byAdding: .hour, value: 1, to: Date()) ?? Date()
        let entry = placeholder(in: context)
        let timeline = Timeline(entries: [entry], policy: .after(nextUpdate))
        completion(timeline)
    }
}

struct GlideWidgetEntry: TimelineEntry {
    let date: Date
    let habits: [WidgetHabit]
    let completedCount: Int
    let scheduledCount: Int
    let topHabitName: String?
    let topHabitColor: Color
}

struct WidgetHabit: Identifiable {
    let id: UUID
    let name: String
    let icon: String
    let colorHex: String
    let isCompleted: Bool
    let intensity: Int
}

struct GlideWidgetEntryView: View {
    let entry: GlideWidgetEntry
    @Environment(\.widgetFamily) private var family

    var body: some View {
        switch family {
        case .systemSmall:
            smallView
        case .systemMedium:
            mediumView
        default:
            smallView
        }
    }

    private var smallView: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Image(systemName: "leaf.fill")
                    .font(.caption)
                Text("Today")
                    .font(.caption.bold())
                Spacer()
                Text("\(entry.completedCount)/\(entry.scheduledCount)")
                    .font(.caption.bold())
            }
            .foregroundStyle(.secondary)

            if let name = entry.topHabitName {
                Text(name)
                    .font(.headline)
                    .lineLimit(2)
            } else {
                Text("No habits today")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            ProgressView(value: progress)
                .tint(entry.topHabitColor)
        }
        .padding(.vertical, 4)
    }

    private var mediumView: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: "leaf.fill")
                    .font(.caption)
                Text("Glide · Today")
                    .font(.caption.bold())
                Spacer()
                Text("\(entry.completedCount) of \(entry.scheduledCount) done")
                    .font(.caption.bold())
            }
            .foregroundStyle(.secondary)

            if entry.habits.isEmpty {
                Spacer()
                Text("Open Glide to add your first habit.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                Spacer()
            } else {
                ForEach(entry.habits.prefix(3)) { habit in
                    HStack {
                        Image(systemName: habit.icon)
                            .foregroundStyle(Color(hex: habit.colorHex))
                            .frame(width: 18)
                        Text(habit.name)
                            .font(.subheadline)
                            .lineLimit(1)
                        Spacer()
                        Image(systemName: habit.isCompleted ? "checkmark.circle.fill" : "circle")
                            .foregroundStyle(habit.isCompleted ? Color(hex: habit.colorHex) : .secondary)
                    }
                }
            }
        }
    }

    private var progress: Double {
        guard entry.scheduledCount > 0 else { return 0 }
        return Double(entry.completedCount) / Double(entry.scheduledCount)
    }
}

private extension View {
    func containerBackgroundForWidget() -> some View {
        if #available(iOS 17.0, *) {
            return AnyView(self.containerBackground(.fill.tertiary, for: .widget))
        } else {
            return AnyView(self.padding())
        }
    }
}
