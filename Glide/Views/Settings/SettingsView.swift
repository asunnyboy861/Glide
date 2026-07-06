import SwiftUI
import SwiftData
import StoreKit
import LocalAuthentication

struct SettingsView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.openURL) private var openURL
    @StateObject private var purchaseManager = PurchaseManager.shared
    @StateObject private var biometricLock = BiometricLock.shared
    @State private var showingPaywall = false
    @State private var showingContactSupport = false
    @State private var showingAbout = false
    @State private var showingArchivedHabits = false
    @State private var showingShareSheet = false
    @State private var exportURL: URL?
    @State private var restoreMessage = ""
    @State private var showRestoreAlert = false
    @State private var isRestoring = false
    @State private var exportError = ""

    private var habits: [Habit] {
        let descriptor = FetchDescriptor<Habit>(sortBy: [SortDescriptor(\.sortOrder)])
        return (try? modelContext.fetch(descriptor)) ?? []
    }

    private var allEntries: [HabitEntry] {
        let descriptor = FetchDescriptor<HabitEntry>(sortBy: [SortDescriptor(\.date)])
        return (try? modelContext.fetch(descriptor)) ?? []
    }

    var body: some View {
        NavigationStack {
            Form {
                upgradeSection
                proFeaturesSection
                helpSection
                resourcesSection
                archivedSection
                aboutSection
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.large)
            .sheet(isPresented: $showingPaywall) { PaywallView() }
            .sheet(isPresented: $showingContactSupport) { ContactSupportView() }
            .sheet(isPresented: $showingAbout) { AboutView() }
            .sheet(isPresented: $showingArchivedHabits) { ArchivedHabitsView() }
            .sheet(isPresented: $showingShareSheet, onDismiss: { exportURL = nil }) {
                if let url = exportURL {
                    ShareSheet(items: [url])
                }
            }
            .alert("Restore", isPresented: $showRestoreAlert) {
                Button("OK", role: .cancel) {}
            } message: {
                Text(restoreMessage)
            }
        }
    }

    private var upgradeSection: some View {
        Section {
            if purchaseManager.isPro {
                HStack {
                    Image(systemName: "checkmark.seal.fill")
                        .foregroundStyle(Color.accentColor)
                    Text("Glide Plus Active")
                        .font(.headline)
                    Spacer()
                    Text("Thank you!")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            } else {
                Button {
                    showingPaywall = true
                } label: {
                    HStack {
                        Image(systemName: "wand.and.stars.inverse")
                            .foregroundStyle(Color.accentColor)
                        VStack(alignment: .leading) {
                            Text("Upgrade to Glide Plus")
                                .foregroundStyle(.primary)
                            Text("$2.99 one-time · lifetime access")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        Spacer()
                        Image(systemName: "chevron.right")
                            .foregroundStyle(.secondary)
                            .font(.caption)
                    }
                }
                .buttonStyle(.plain)
            }

            Button {
                Task {
                    isRestoring = true
                    await purchaseManager.restorePurchases()
                    isRestoring = false
                    if purchaseManager.isPro {
                        restoreMessage = "Glide Plus restored. Enjoy!"
                    } else {
                        restoreMessage = "No previous purchase found."
                    }
                    showRestoreAlert = true
                }
            } label: {
                HStack {
                    if isRestoring {
                        ProgressView()
                    } else {
                        Image(systemName: "arrow.clockwise")
                    }
                    Text("Restore Purchases")
                }
            }
            .disabled(isRestoring)
            .accessibilityHint("Restore previous Glide Plus purchase")
        } header: {
            Text("Glide Plus")
        }
    }

    private var proFeaturesSection: some View {
        Section {
            toggleRow(
                icon: "faceid",
                title: "Biometric Lock",
                subtitle: biometricLock.biometryType == .faceID ? "Face ID" : (biometricLock.biometryType == .opticID ? "Optic ID" : "Touch ID"),
                isOn: Binding(
                    get: { biometricLock.isEnabled },
                    set: { newValue in
                        if newValue && !biometricLock.canEvaluate {
                            exportError = "Biometrics not available on this device."
                            return
                        }
                        biometricLock.isEnabled = newValue
                    }
                ),
                requiresPro: true
            )

            Button {
                exportData(format: .csv)
            } label: {
                labelRow(icon: "tablecells", title: "Export as CSV", requiresPro: true)
            }
            .buttonStyle(.plain)
            .disabled(!purchaseManager.isPro && !exportError.isEmpty)

            Button {
                exportData(format: .json)
            } label: {
                labelRow(icon: "curlybraces", title: "Export as JSON", requiresPro: true)
            }
            .buttonStyle(.plain)

            Button {
                exportData(format: .pdf)
            } label: {
                labelRow(icon: "doc.richtext", title: "Export as PDF", requiresPro: true)
            }
            .buttonStyle(.plain)
        } header: {
            Text("Pro Features")
        } footer: {
            if !purchaseManager.isPro {
                Text("Upgrade to Glide Plus to unlock these features.")
                    .font(.caption)
            } else if !exportError.isEmpty {
                Text(exportError)
                    .font(.caption)
                    .foregroundStyle(.red)
            }
        }
    }

    private var helpSection: some View {
        Section {
            NavigationLink {
                ContactSupportView()
            } label: {
                labelRow(icon: "envelope", title: "Contact Support", requiresPro: false)
            }

            Button {
                openURL(AppConfig.supportPageURL)
            } label: {
                labelRow(icon: "questionmark.circle", title: "Support Page", requiresPro: false)
            }
            .buttonStyle(.plain)
        } header: {
            Text("Help")
        }
    }

    private var resourcesSection: some View {
        Section {
            Button {
                openURL(AppConfig.privacyPageURL)
            } label: {
                labelRow(icon: "hand.raised.fill", title: "Privacy Policy", requiresPro: false)
            }
            .buttonStyle(.plain)

            Button {
                openURL(AppConfig.termsPageURL)
            } label: {
                labelRow(icon: "doc.text", title: "Terms of Use", requiresPro: false)
            }
            .buttonStyle(.plain)
        } header: {
            Text("Resources")
        }
    }

    private var archivedSection: some View {
        Section {
            Button {
                showingArchivedHabits = true
            } label: {
                labelRow(icon: "archivebox", title: "Archived Habits", requiresPro: false)
            }
            .buttonStyle(.plain)
        } header: {
            Text("Data")
        }
    }

    private var aboutSection: some View {
        Section {
            Button {
                showingAbout = true
            } label: {
                labelRow(icon: "info.circle", title: "About Glide", requiresPro: false)
            }
            .buttonStyle(.plain)

            HStack {
                Label("Version", systemImage: "tag")
                Spacer()
                Text(AppConfig.appVersion)
                    .foregroundStyle(.secondary)
                    .font(.footnote)
            }
        } header: {
            Text("About")
        }
    }

    private func labelRow(icon: String, title: String, requiresPro: Bool) -> some View {
        HStack {
            Image(systemName: icon)
                .foregroundStyle(requiresPro && !purchaseManager.isPro ? .secondary : Color.accentColor)
                .frame(width: 24)
            Text(title)
            if requiresPro && !purchaseManager.isPro {
                Text("PRO")
                    .font(.caption2.bold())
                    .padding(.horizontal, 6)
                    .padding(.vertical, 2)
                    .background(Color.accentColor.opacity(0.15))
                    .foregroundStyle(Color.accentColor)
                    .clipShape(Capsule())
            }
            Spacer()
            Image(systemName: "chevron.right")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
    }

    private func toggleRow(icon: String, title: String, subtitle: String, isOn: Binding<Bool>, requiresPro: Bool) -> some View {
        HStack {
            Image(systemName: icon)
                .foregroundStyle(requiresPro && !purchaseManager.isPro ? .secondary : Color.accentColor)
                .frame(width: 24)
            VStack(alignment: .leading) {
                Text(title)
                Text(subtitle)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            Toggle("", isOn: isOn)
                .labelsHidden()
                .disabled(requiresPro && !purchaseManager.isPro)
        }
    }

    private enum ExportFormat { case csv, json, pdf }

    private func exportData(format: ExportFormat) {
        guard purchaseManager.isPro else {
            showingPaywall = true
            return
        }
        let url: URL?
        switch format {
        case .csv: url = ExportManager.shared.exportCSV(habits: habits, entries: allEntries)
        case .json: url = ExportManager.shared.exportJSON(habits: habits, entries: allEntries)
        case .pdf: url = ExportManager.shared.exportPDF(habits: habits, entries: allEntries)
        }
        if let url = url {
            exportURL = url
            showingShareSheet = true
            exportError = ""
        } else {
            exportError = "Export failed. Please try again."
        }
    }
}

struct AboutView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.openURL) private var openURL

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    VStack(spacing: 12) {
                        Image(systemName: "leaf.fill")
                            .font(.system(size: 56))
                            .foregroundStyle(Color.accentColor)
                            .accessibilityHidden(true)

                        Text("Glide")
                            .font(.title.bold())

                        Text(AppConfig.appVersion)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    .padding(.top, 20)

                    VStack(spacing: 16) {
                        aboutCard(
                            icon: "leaf",
                            title: "No Streaks. Just Progress.",
                            body: "Glide replaces the punishment of broken streaks with a 28-day momentum score. Miss a day? Your score gently declines — and bounces back when you return."
                        )
                        aboutCard(
                            icon: "chart.bar.fill",
                            title: "Momentum Over Perfection",
                            body: "A 16-week grid shows your history at a glance. Partial completion counts. 0–5 intensity scale captures effort, not just binary success."
                        )
                        aboutCard(
                            icon: "hand.thumbsup.fill",
                            title: "Forgiveness Built In",
                            body: "Yesterday is gone. Today is a fresh start. Backfill missed habits and keep going."
                        )
                    }
                    .padding(.horizontal, 20)

                    VStack(spacing: 8) {
                        Text("Made with care for habit-builders everywhere.")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        Button {
                            openURL(AppConfig.supportPageURL)
                        } label: {
                            Text("Support")
                                .font(.caption)
                                .foregroundStyle(Color.accentColor)
                        }
                    }
                    .padding(.top, 16)
                    .padding(.bottom, 32)
                }
            }
            .navigationTitle("About")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }

    private func aboutCard(icon: String, title: String, body: String) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundStyle(Color.accentColor)
            Text(title)
                .font(.headline)
            Text(body)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(20)
        .background(Color(.secondarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }
}

struct ArchivedHabitsView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    private var archivedHabits: [Habit] {
        let descriptor = FetchDescriptor<Habit>(
            predicate: #Predicate { $0.archivedAt != nil },
            sortBy: [SortDescriptor(\.archivedAt, order: .reverse)]
        )
        return (try? modelContext.fetch(descriptor)) ?? []
    }

    var body: some View {
        NavigationStack {
            List {
                if archivedHabits.isEmpty {
                    Text("No archived habits.")
                        .foregroundStyle(.secondary)
                } else {
                    ForEach(archivedHabits) { habit in
                        HStack {
                            Image(systemName: habit.icon)
                                .foregroundStyle(habit.colorHex.toColor())
                                .frame(width: 24)
                            VStack(alignment: .leading) {
                                Text(habit.name)
                                if let archived = habit.archivedAt {
                                    Text("Archived \(archived.formatted(date: .abbreviated, time: .omitted))")
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                            }
                            Spacer()
                            Button("Restore") {
                                habit.archivedAt = nil
                                try? modelContext.save()
                            }
                            .foregroundStyle(Color.accentColor)
                        }
                    }
                    .onDelete { offsets in
                        for index in offsets {
                            let habit = archivedHabits[index]
                            modelContext.delete(habit)
                        }
                        try? modelContext.save()
                    }
                }
            }
            .navigationTitle("Archived Habits")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
}

struct ShareSheet: UIViewControllerRepresentable {
    let items: [Any]

    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: items, applicationActivities: nil)
    }

    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}
