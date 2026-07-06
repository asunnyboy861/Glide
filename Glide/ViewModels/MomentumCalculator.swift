import Foundation

enum MomentumCalculator {
    static func buildGrid(habit: Habit, entries: [HabitEntry], weeks: Int = AppConfig.momentumWeeks) -> MomentumGrid {
        let calendar = Calendar.current
        let today = Date()

        guard let weeksAgo = calendar.date(byAdding: .weekOfYear, value: -(weeks - 1), to: today),
              let gridStart = calendar.date(byAdding: .day, value: -(calendar.component(.weekday, from: weeksAgo) - 1), to: weeksAgo) else {
            return MomentumGrid(habitID: habit.id, weeks: weeks, grid: [], momentumScore: 0, totalCompletions: 0, completionRate: 0, averageIntensity: 0, currentMomentum: 0, bestMomentum: 0)
        }

        let relevantEntries = entries.filter { $0.date >= gridStart }
        let entryDict = Dictionary(
            relevantEntries.map { (calendar.startOfDay(for: $0.date), $0.intensity) },
            uniquingKeysWith: { _, last in last }
        )

        var grid: [[DayCell]] = []
        for weekIndex in 0..<weeks {
            var week: [DayCell] = []
            for dayIndex in 0..<7 {
                let dayOffset = weekIndex * 7 + dayIndex
                guard let date = calendar.date(byAdding: .day, value: dayOffset, to: gridStart) else { continue }
                let intensity = entryDict[calendar.startOfDay(for: date)] ?? 0
                let isToday = calendar.isDateInToday(date)
                let isFuture = date > today
                let isScheduled = habit.isScheduledOn(date: date)
                week.append(DayCell(date: date, intensity: intensity, isToday: isToday, isFuture: isFuture, isScheduled: isScheduled))
            }
            grid.append(week)
        }

        let allCells = grid.flatMap { $0 }
        let recentCells = allCells.filter {
            !$0.isFuture && $0.date >= calendar.date(byAdding: .day, value: -AppConfig.momentumWindowDays, to: today)!
        }
        let totalPossible = recentCells.count
        let totalActual = recentCells.reduce(0.0) { $0 + Double($1.intensity) / 5.0 }
        let momentumScore = totalPossible > 0 ? Int((totalActual / Double(totalPossible)) * 100) : 0

        let validEntries = relevantEntries.filter { $0.intensity > 0 }
        let totalCompletions = validEntries.count
        let scheduledPastCells = allCells.filter { !$0.isFuture && $0.date <= today }
        let completionRate = scheduledPastCells.isEmpty ? 0 : Double(validEntries.count) / Double(scheduledPastCells.count)
        let averageIntensity = validEntries.isEmpty ? 0 : Double(validEntries.map(\.intensity).reduce(0, +)) / Double(validEntries.count)

        let (currentMomentum, bestMomentum) = computeMomentumStreaks(allCells: allCells, today: today, calendar: calendar)

        return MomentumGrid(
            habitID: habit.id,
            weeks: weeks,
            grid: grid,
            momentumScore: momentumScore,
            totalCompletions: totalCompletions,
            completionRate: completionRate,
            averageIntensity: averageIntensity,
            currentMomentum: currentMomentum,
            bestMomentum: bestMomentum
        )
    }

    private static func computeMomentumStreaks(allCells: [DayCell], today: Date, calendar: Calendar) -> (current: Int, best: Int) {
        let pastCells = allCells.filter { !$0.isFuture }.sorted { $0.date < $1.date }
        guard !pastCells.isEmpty else { return (0, 0) }

        var current = 0
        var best = 0
        var runningStreak = 0

        for cell in pastCells {
            if cell.intensity >= 0 && calendar.isDateInToday(cell.date) {
                runningStreak = max(runningStreak, 0)
                if cell.intensity > 0 || cell.isToday {
                    runningStreak += 1
                }
                current = runningStreak
            } else if cell.intensity > 0 {
                runningStreak += 1
                best = max(best, runningStreak)
            } else if cell.intensity == 0 && cell.date < today {
                runningStreak = 0
            }
        }
        best = max(best, current)
        return (current, best)
    }

    static func needsYesterdayBackfill(habits: [Habit], entries: [HabitEntry]) -> [Habit] {
        let calendar = Calendar.current
        let yesterday = calendar.date(byAdding: .day, value: -1, to: calendar.startOfDay(for: Date()))!
        let yesterdayEntries = entries.filter { $0.date == yesterday }
        let habitsWithEntry = Set(yesterdayEntries.map { $0.habitID })
        return habits.filter { habit in
            habit.isScheduledOn(date: yesterday) && !habitsWithEntry.contains(habit.id) && habit.archivedAt == nil
        }
    }
}
