import SwiftUI
import SwiftData

struct TodayView: View {
    @Environment(\.modelContext) private var modelContext
    @State private var viewModel: HabitViewModel?
    @State private var showingAddHabit = false
    @State private var selectedHabit: Habit?
    @State private var showingIntensityPicker: Habit?
    @State private var backfilledHabits: Set<UUID> = []

    var body: some View {
        NavigationStack {
            Group {
                if let viewModel = viewModel {
                    contentView(viewModel: viewModel)
                } else {
                    ProgressView()
                }
            }
            .navigationTitle("Today")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    NavigationLink {
                        SettingsView()
                    } label: {
                        Image(systemName: "gearshape")
                            .accessibilityLabel("Settings")
                    }
                }
            }
            .sheet(item: $selectedHabit) { habit in
                HabitDetailView(habit: habit)
            }
            .sheet(item: $showingIntensityPicker) { habit in
                IntensityPickerView(habit: habit) { intensity, note in
                    viewModel?.checkInWithIntensity(habit: habit, intensity: intensity, note: note)
                }
            }
            .sheet(isPresented: $showingAddHabit) {
                AddHabitView()
            }
        }
    }

    @ViewBuilder
    private func contentView(viewModel: HabitViewModel) -> some View {
        if viewModel.activeHabits.isEmpty {
            EmptyStateView(showingAddHabit: $showingAddHabit)
        } else {
            ScrollView {
                LazyVStack(spacing: 16) {
                    if !viewModel.yesterdayBackfillHabits.isEmpty {
                        ForgivenessBannerView(
                            habits: viewModel.yesterdayBackfillHabits,
                            onBackfill: { habit in
                                viewModel.backfillYesterday(habit: habit, intensity: 5)
                                backfilledHabits.insert(habit.id)
                            },
                            onDismiss: {
                                viewModel.dismissYesterdayBackfill()
                            }
                        )
                    }

                    ProgressCardView(
                        completed: viewModel.completedTodayCount,
                        total: viewModel.scheduledTodayCount,
                        progress: viewModel.todayProgress
                    )

                    ForEach(viewModel.activeHabits.filter { $0.isScheduledOn(date: Date()) }) { habit in
                        HabitCardView(
                            habit: habit,
                            isCompleted: viewModel.isCompletedToday(habit: habit),
                            intensity: viewModel.entryForToday(habit: habit)?.intensity ?? 0,
                            momentumGrid: viewModel.momentumGrids[habit.id]
                        )
                        .onTapGesture {
                            viewModel.toggleCheckIn(habit: habit)
                        }
                        .onLongPressGesture {
                            HapticManager.shared.light()
                            showingIntensityPicker = habit
                        }
                        .accessibilityHint("Double tap to toggle check-in. Long press for intensity picker.")
                        .accessibilityLabel("\(habit.name), \(viewModel.isCompletedToday(habit: habit) ? "completed" : "not completed")")
                        .contextMenu {
                            Button {
                                selectedHabit = habit
                            } label: {
                                Label("Details", systemImage: "info.circle")
                            }
                            Button {
                                showingIntensityPicker = habit
                            } label: {
                                Label("Set Intensity", systemImage: "slider.horizontal.3")
                            }
                            Button(role: .destructive) {
                                viewModel.skipToday(habit: habit)
                            } label: {
                                Label("Skip Today", systemImage: "xmark.circle")
                            }
                        }
                    }

                    if !viewModel.activeHabits.filter({ !$0.isScheduledOn(date: Date()) }).isEmpty {
                        Section {
                            ForEach(viewModel.activeHabits.filter { !$0.isScheduledOn(date: Date()) }) { habit in
                                HabitCardView(
                                    habit: habit,
                                    isCompleted: viewModel.isCompletedToday(habit: habit),
                                    intensity: viewModel.entryForToday(habit: habit)?.intensity ?? 0,
                                    momentumGrid: viewModel.momentumGrids[habit.id],
                                    isDimmed: true
                                )
                                .onTapGesture {
                                    viewModel.toggleCheckIn(habit: habit)
                                }
                                .accessibilityHint("Rest day. Double tap to check in anyway.")
                            }
                        } header: {
                            HStack {
                                Text("Rest Day")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                                Spacer()
                            }
                            .padding(.top, 8)
                        }
                    }

                    AddHabitButton(isEnabled: viewModel.canAddHabit()) {
                        if !viewModel.canAddHabit() {
                            viewModel.showPaywall = true
                        } else {
                            showingAddHabit = true
                        }
                    }
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 32)
            }
            .sheet(isPresented: Binding(
                get: { viewModel.showPaywall },
                set: { viewModel.showPaywall = $0 }
            )) {
                PaywallView()
            }
            .onAppear {
                ReminderManager.shared.registerCategories()
                Task { _ = await ReminderManager.shared.requestPermission() }
            }
        }
    }
}

struct EmptyStateView: View {
    @Binding var showingAddHabit: Bool

    var body: some View {
        VStack(spacing: 24) {
            Image(systemName: "leaf.fill")
                .font(.system(size: 64))
                .foregroundStyle(Color.accentColor.opacity(0.7))
                .accessibilityHidden(true)

            VStack(spacing: 8) {
                Text("Welcome to Glide")
                    .font(.title2.bold())
                Text("No streaks. Just progress.\nTap below to add your first habit.")
                    .font(.body)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
            }

            Button {
                showingAddHabit = true
            } label: {
                Label("Add Your First Habit", systemImage: "plus.circle.fill")
                    .font(.headline)
                    .padding(.horizontal, 24)
                    .padding(.vertical, 12)
            }
            .buttonStyle(.borderedProminent)
            .accessibilityHint("Open the add habit view")
        }
        .padding(32)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

struct ProgressCardView: View {
    let completed: Int
    let total: Int
    let progress: Double

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Today's Progress")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Text("\(completed) of \(total) habits")
                        .font(.title3.bold())
                }
                Spacer()
                Text("\(Int(progress * 100))%")
                    .font(.title2.bold())
                    .foregroundStyle(Color.accentColor)
            }
            ProgressView(value: progress)
                .progressViewStyle(.linear)
                .tint(Color.accentColor)
        }
        .padding(16)
        .background(Color(.secondarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .accessibilityLabel("Today's progress: \(completed) of \(total) habits completed, \(Int(progress * 100)) percent")
    }
}

struct ForgivenessBannerView: View {
    let habits: [Habit]
    let onBackfill: (Habit) -> Void
    let onDismiss: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Yesterday is gone.")
                        .font(.headline)
                    Text("Today is a fresh start. Backfill any missed habits?")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                Button {
                    onDismiss()
                } label: {
                    Image(systemName: "xmark")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Dismiss banner")
            }

            VStack(spacing: 6) {
                ForEach(habits) { habit in
                    HStack {
                        Image(systemName: habit.icon)
                            .foregroundStyle(habit.colorHex.toColor())
                            .frame(width: 20)
                        Text(habit.name)
                            .font(.subheadline)
                        Spacer()
                        Button {
                            onBackfill(habit)
                        } label: {
                            Text("Backfill")
                                .font(.caption.bold())
                                .padding(.horizontal, 12)
                                .padding(.vertical, 6)
                                .background(habit.colorHex.toColor().opacity(0.15))
                                .foregroundStyle(habit.colorHex.toColor())
                                .clipShape(Capsule())
                        }
                        .buttonStyle(.plain)
                        .accessibilityHint("Backfill yesterday's check-in for \(habit.name)")
                    }
                    .padding(.vertical, 2)
                }
            }
        }
        .padding(16)
        .background(Color.accentColor.opacity(0.08))
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(Color.accentColor.opacity(0.2), lineWidth: 1)
        )
        .accessibilityElement(children: .contain)
    }
}

struct AddHabitButton: View {
    let isEnabled: Bool
    let action: () -> Void

    var body: some View {
        Button {
            action()
        } label: {
            HStack {
                Image(systemName: "plus")
                Text("Add Habit")
                    .fontWeight(.medium)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .background(Color(.secondarySystemBackground))
            .foregroundStyle(isEnabled ? Color.accentColor : .secondary)
            .clipShape(RoundedRectangle(cornerRadius: 14))
        }
        .buttonStyle(.plain)
        .accessibilityHint(isEnabled ? "Open the add habit view" : "Upgrade to add more habits")
    }
}
