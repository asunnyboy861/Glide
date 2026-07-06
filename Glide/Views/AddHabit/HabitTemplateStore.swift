import SwiftUI

struct HabitTemplate: Identifiable, Hashable {
    let id = UUID()
    let name: String
    let icon: String
    let colorHex: String
    let frequency: HabitFrequency
    let targetValue: Int
    let unit: String
}

enum HabitTemplateStore {
    static let templates: [HabitTemplate] = [
        HabitTemplate(name: "Drink Water", icon: "drop.fill", colorHex: "#007AFF", frequency: .daily, targetValue: 8, unit: "cups"),
        HabitTemplate(name: "Read", icon: "book.fill", colorHex: "#FF9500", frequency: .daily, targetValue: 30, unit: "min"),
        HabitTemplate(name: "Exercise", icon: "figure.run", colorHex: "#34C759", frequency: .daily, targetValue: 0, unit: ""),
        HabitTemplate(name: "Meditate", icon: "leaf.fill", colorHex: "#AF52DE", frequency: .daily, targetValue: 10, unit: "min"),
        HabitTemplate(name: "Sleep Early", icon: "moon.fill", colorHex: "#5856D6", frequency: .daily, targetValue: 0, unit: ""),
        HabitTemplate(name: "Journal", icon: "square.and.pencil", colorHex: "#FF2D55", frequency: .daily, targetValue: 0, unit: ""),
        HabitTemplate(name: "Walk", icon: "figure.walk", colorHex: "#5AC8FA", frequency: .daily, targetValue: 10000, unit: "steps"),
        HabitTemplate(name: "Vitamins", icon: "pill.fill", colorHex: "#34C759", frequency: .daily, targetValue: 0, unit: ""),
        HabitTemplate(name: "No Sugar", icon: "xmark.octagon.fill", colorHex: "#FF3B30", frequency: .daily, targetValue: 0, unit: ""),
        HabitTemplate(name: "Stretch", icon: "figure.flexibility", colorHex: "#5AC8FA", frequency: .daily, targetValue: 5, unit: "min"),
        HabitTemplate(name: "Practice Guitar", icon: "guitars.fill", colorHex: "#FF9500", frequency: .daily, targetValue: 20, unit: "min"),
        HabitTemplate(name: "Learn Language", icon: "character.bubble.fill", colorHex: "#AF52DE", frequency: .daily, targetValue: 15, unit: "min"),
        HabitTemplate(name: "Call Family", icon: "phone.fill", colorHex: "#FF2D55", frequency: .weekly(days: [1, 4]), targetValue: 0, unit: ""),
        HabitTemplate(name: "Garden", icon: "tree.fill", colorHex: "#34C759", frequency: .weekly(days: [6, 7]), targetValue: 0, unit: ""),
        HabitTemplate(name: "Deep Work", icon: "brain.head.profile", colorHex: "#5856D6", frequency: .daily, targetValue: 90, unit: "min"),
        HabitTemplate(name: "Inbox Zero", icon: "envelope.fill", colorHex: "#007AFF", frequency: .daily, targetValue: 0, unit: ""),
        HabitTemplate(name: "Cook Meal", icon: "fork.knife", colorHex: "#FF9500", frequency: .daily, targetValue: 0, unit: ""),
        HabitTemplate(name: "Save Money", icon: "dollarsign.circle.fill", colorHex: "#34C759", frequency: .daily, targetValue: 10, unit: "dollars"),
        HabitTemplate(name: "Practice Gratitude", icon: "heart.fill", colorHex: "#FF2D55", frequency: .daily, targetValue: 3, unit: "things"),
        HabitTemplate(name: "Cold Shower", icon: "snowflake", colorHex: "#5AC8FA", frequency: .daily, targetValue: 0, unit: "")
    ]
}

enum HabitPalette {
    static let colors: [(name: String, hex: String)] = [
        ("Blue", "#007AFF"),
        ("Green", "#34C759"),
        ("Orange", "#FF9500"),
        ("Pink", "#FF2D55"),
        ("Purple", "#AF52DE"),
        ("Teal", "#5AC8FA"),
        ("Indigo", "#5856D6"),
        ("Red", "#FF3B30")
    ]
}

enum HabitIconLibrary {
    static let icons: [String] = [
        "drop.fill", "book.fill", "figure.run", "leaf.fill", "moon.fill",
        "square.and.pencil", "figure.walk", "pill.fill", "xmark.octagon.fill",
        "figure.flexibility", "guitars.fill", "character.bubble.fill", "phone.fill",
        "tree.fill", "brain.head.profile", "envelope.fill", "fork.knife",
        "dollarsign.circle.fill", "heart.fill", "snowflake", "flame.fill",
        "sun.max.fill", "star.fill", "bell.fill", "alarm.fill", "pencil",
        "paintbrush.fill", "music.note", "camera.fill", "bicycle",
        "dumbbell.fill", "sportscourt.fill", "birthday.cake.fill",
        "cup.and.saucer.fill", "carrot.fill", "car.fill"
    ]
}
