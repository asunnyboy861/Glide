import SwiftUI

struct MomentumGridView: View {
    let grid: MomentumGrid
    let habitColor: Color

    private let cellSize: CGFloat = 14
    private let spacing: CGFloat = 3

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Momentum")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Text("\(grid.momentumScore)%")
                        .font(.title2.bold())
                        .foregroundStyle(habitColor)
                }
                Spacer()
                VStack(alignment: .trailing, spacing: 2) {
                    Text("Last 28 days")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                    Text("\(grid.totalCompletions) entries")
                        .font(.caption.bold())
                }
            }

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: spacing) {
                    ForEach(0..<grid.weeks, id: \.self) { weekIndex in
                        VStack(spacing: spacing) {
                            ForEach(0..<7, id: \.self) { dayIndex in
                                if weekIndex < grid.grid.count, dayIndex < grid.grid[weekIndex].count {
                                    let cell = grid.grid[weekIndex][dayIndex]
                                    cellView(cell: cell)
                                }
                            }
                        }
                    }
                }
                .padding(.vertical, 2)
            }
        }
        .accessibilityElement(children: .contain)
        .accessibilityLabel("Momentum grid showing 16 weeks of activity. Current momentum score \(grid.momentumScore) percent")
    }

    @ViewBuilder
    private func cellView(cell: DayCell) -> some View {
        RoundedRectangle(cornerRadius: 3)
            .fill(colorFor(intensity: cell.intensity, isFuture: cell.isFuture))
            .frame(width: cellSize, height: cellSize)
            .overlay {
                if cell.isToday {
                    RoundedRectangle(cornerRadius: 3)
                        .stroke(Color.primary.opacity(0.4), lineWidth: 1.5)
                }
            }
            .accessibilityLabel(cell.isFuture ? "Future date" : "Date \(cell.date.formatted(date: .abbreviated, time: .omitted)), intensity \(cell.intensity) of 5")
    }

    private func colorFor(intensity: Int, isFuture: Bool) -> Color {
        if isFuture { return Color.gray.opacity(0.05) }
        return habitColor.opacity(habitColor.opacityForIntensity(intensity))
    }
}

struct MomentumThumbnail: View {
    let grid: MomentumGrid
    let habitColor: Color

    private let cellSize: CGFloat = 8
    private let spacing: CGFloat = 2

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: spacing) {
                ForEach(0..<grid.weeks, id: \.self) { weekIndex in
                    VStack(spacing: spacing) {
                        ForEach(0..<7, id: \.self) { dayIndex in
                            if weekIndex < grid.grid.count, dayIndex < grid.grid[weekIndex].count {
                                let cell = grid.grid[weekIndex][dayIndex]
                                RoundedRectangle(cornerRadius: 1.5)
                                    .fill(cell.isFuture ? Color.gray.opacity(0.05) : habitColor.opacity(habitColor.opacityForIntensity(cell.intensity)))
                                    .frame(width: cellSize, height: cellSize)
                                    .overlay {
                                        if cell.isToday {
                                            RoundedRectangle(cornerRadius: 1.5)
                                                .stroke(Color.primary.opacity(0.4), lineWidth: 1)
                                        }
                                    }
                            }
                        }
                    }
                }
            }
        }
        .accessibilityLabel("Momentum thumbnail. Score \(grid.momentumScore) percent")
    }
}
