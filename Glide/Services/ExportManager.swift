import Foundation
import SwiftUI
import UIKit

@MainActor
final class ExportManager {
    static let shared = ExportManager()
    private init() {}

    func exportCSV(habits: [Habit], entries: [HabitEntry]) -> URL? {
        var rows: [String] = ["Habit,Date,Intensity,Note,Mood"]
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        for entry in entries.sorted(by: { $0.date < $1.date }) {
            let habitName = habits.first { $0.id == entry.habitID }?.name ?? "Unknown"
            let escapedNote = entry.note.replacingOccurrences(of: "\"", with: "\"\"")
            let escapedName = habitName.replacingOccurrences(of: "\"", with: "\"\"")
            rows.append("\"\(escapedName)\",\(formatter.string(from: entry.date)),\(entry.intensity),\"\(escapedNote)\",\"\(entry.mood)\"")
        }
        let csv = rows.joined(separator: "\n")
        return writeTempFile(content: csv, filename: "Glide-Export-\(timestamp()).csv")
    }

    func exportJSON(habits: [Habit], entries: [HabitEntry]) -> URL? {
        let habitsArray: [[String: Any]] = habits.map { habit in
            [
                "id": habit.id.uuidString,
                "name": habit.name,
                "icon": habit.icon,
                "color": habit.colorHex,
                "frequencyType": habit.frequencyType,
                "targetValue": habit.targetValue,
                "unit": habit.unit,
                "createdAt": ISO8601DateFormatter().string(from: habit.createdAt)
            ]
        }
        let entriesArray: [[String: Any]] = entries.map { entry in
            [
                "id": entry.id.uuidString,
                "habitID": entry.habitID.uuidString,
                "date": ISO8601DateFormatter().string(from: entry.date),
                "intensity": entry.intensity,
                "note": entry.note,
                "mood": entry.mood
            ]
        }
        let data: [String: Any] = [
            "exportedAt": ISO8601DateFormatter().string(from: Date()),
            "habits": habitsArray,
            "entries": entriesArray
        ]
        guard let jsonData = try? JSONSerialization.data(withJSONObject: data, options: .prettyPrinted) else { return nil }
        let tempURL = FileManager.default.temporaryDirectory.appendingPathComponent("Glide-Export-\(timestamp()).json")
        try? jsonData.write(to: tempURL)
        return tempURL
    }

    func exportPDF(habits: [Habit], entries: [HabitEntry]) -> URL? {
        let renderer = UIGraphicsPDFRenderer(bounds: CGRect(x: 0, y: 0, width: 612, height: 792))
        let tempURL = FileManager.default.temporaryDirectory.appendingPathComponent("Glide-Export-\(timestamp()).pdf")

        do {
            try renderer.writePDF(to: tempURL) { context in
                context.beginPage()
                let title = "Glide Data Export"
                let titleAttrs: [NSAttributedString.Key: Any] = [
                    .font: UIFont.boldSystemFont(ofSize: 24)
                ]
                title.draw(at: CGPoint(x: 40, y: 40), withAttributes: titleAttrs)

                let dateFormatter = DateFormatter()
                dateFormatter.dateStyle = .medium
                let exportDate = "Exported: \(dateFormatter.string(from: Date()))"
                exportDate.draw(at: CGPoint(x: 40, y: 80), withAttributes: [
                    .font: UIFont.systemFont(ofSize: 12),
                    .foregroundColor: UIColor.darkGray
                ])

                var y: CGFloat = 120
                let bodyAttrs: [NSAttributedString.Key: Any] = [
                    .font: UIFont.systemFont(ofSize: 12)
                ]
                for habit in habits {
                    let habitEntries = entries.filter { $0.habitID == habit.id }
                    let line = "\(habit.icon) \(habit.name) — \(habitEntries.count) entries (avg intensity \(String(format: "%.1f", Double(habitEntries.map(\.intensity).reduce(0, +)) / max(1, Double(habitEntries.count)))))"
                    line.draw(at: CGPoint(x: 40, y: y), withAttributes: bodyAttrs)
                    y += 20
                    if y > 750 {
                        context.beginPage()
                        y = 40
                    }
                }
            }
            return tempURL
        } catch {
            return nil
        }
    }

    private func writeTempFile(content: String, filename: String) -> URL? {
        let tempURL = FileManager.default.temporaryDirectory.appendingPathComponent(filename)
        do {
            try content.write(to: tempURL, atomically: true, encoding: .utf8)
            return tempURL
        } catch {
            return nil
        }
    }

    private func timestamp() -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd-HHmmss"
        return formatter.string(from: Date())
    }

    func presentShareSheet(url: URL) {
        let activityVC = UIActivityViewController(activityItems: [url], applicationActivities: nil)
        if let scene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
           let root = scene.windows.first?.rootViewController {
            root.present(activityVC, animated: true)
        }
    }
}
