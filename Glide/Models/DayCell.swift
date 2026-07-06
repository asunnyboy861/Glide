import Foundation

struct DayCell: Identifiable, Hashable {
    let id = UUID()
    let date: Date
    let intensity: Int
    let isToday: Bool
    let isFuture: Bool
    let isScheduled: Bool
}

struct MomentumGrid: Identifiable {
    let id = UUID()
    let habitID: UUID
    let weeks: Int
    let grid: [[DayCell]]
    let momentumScore: Int
    let totalCompletions: Int
    let completionRate: Double
    let averageIntensity: Double
    let currentMomentum: Int
    let bestMomentum: Int
}
