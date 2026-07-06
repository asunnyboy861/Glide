# Glide — iOS Development Guide

> **Source**: Translated from `TR-20260706-习惯打卡器操作指南.MD` (V1.0, 2026-07-06)
> **Bundle ID**: `com.zzoutuo.Glide` | **Min iOS**: 17.0 | **Category**: Health & Fitness

## Executive Summary

**Glide** is a stress-free habit tracker that replaces the anxiety-inducing "streak" mechanic with a forgiving **Momentum Grid** and a **0–5 intensity scale**. Targeted at ADHD users and self-improvement seekers who feel punished by traditional streak-based apps, Glide delivers a 1-tap check-in experience, partial-credit logging, and an explicit "Skip Today" forgiveness button.

### Product Vision
- **Core Promise**: "No streaks. Just progress."
- **Differentiators**:
  1. No streak system — momentum is a 28-day weighted completion rate, never resets to zero
  2. 0–5 intensity scale — partial completion counts (e.g., 3/5 = "did half")
  3. Forgiveness mechanism — "Yesterday is gone. Today is a fresh start." (no red X, no guilt language)
  4. One-time $2.99 purchase — no subscription, ever
  5. 1-tap check-in from app and interactive home screen widget
  6. iCloud sync via SwiftData + CloudKit (privacy-first, no third-party server)
- **Target Audience**: ADHD users, self-improvement enthusiasts, anti-subscription users
- **Monetization**: Freemium (free: 3 habits; $2.99 one-time: unlimited)

## Competitive Analysis

| App | Rating | Price | Streaks | ADHD-Friendly | Widget | Key Weakness | Glide Advantage |
|-----|--------|-------|---------|---------------|--------|--------------|-----------------|
| Streaks | 9.3/10 | $4.99 one-time | ✓ (core) | ✗ | ✓ | Streak-break anxiety severe | No streaks, cheaper 40% |
| Just Habits | 8.5/10 | $4.99 one-time | ✗ (momentum grid) | Partial | ✓ | New app, few reviews | Finer 0–5 intensity scale |
| Habitica | 9.0/10 | $4.99/mo subscription | ✓ | Partial | Limited | Over-gamification, subscription | No gamification pressure, one-time |
| DopaLoop | 5.0/10 | Subscription | ✗ (forgiving streak) | ✓ | ✓ | German-only, subscription | English, one-time, cheaper |
| Productive | 8.8/10 | $29.99/yr subscription | ✓ | ✗ | ✓ | Expensive subscription | $2.99 once saves $27/yr |
| Done | 8.1/10 | $4.99/mo subscription | ✓ | ✗ | ✓ | Subscription model | One-time purchase |
| Way of Life | 8.6/10 | $24.99/yr subscription | ✓ (Chains) | ✗ | Limited | Subscription, limited widgets | One-time, full widgets |

## Apple Design Guidelines Compliance

- **HIG § Interaction — Haptic Feedback**: All primary actions (check-in, intensity save, skip) trigger `UIImpactFeedbackGenerator` to confirm the operation physically.
- **HIG § Visual Design — Color**: Habit colors use the system palette (`Color(hex:)` extension) and adapt to Light/Dark mode automatically. Contrast ratios meet WCAG AA (≥4.5:1 for body text).
- **HIG § Accessibility — VoiceOver**: Every interactive element exposes `accessibilityLabel` / `accessibilityHint`. Momentum grid cells expose `accessibilityValue("85% momentum")`.
- **HIG § Accessibility — Dynamic Type**: Layouts use `Font` system styles (`.largeTitle`, `.body`) that scale from XS to XXXL without truncation.
- **HIG § Modularity — Widgets**: `WidgetKit` widgets use `.containerBackground` (iOS 17+) for proper StandBy and Lock Screen rendering.
- **App Store Review Guideline 2.1 — App Completeness**: All buttons are functional; no dead UI. Free-tier limit (3 habits) enforced at `HabitViewModel.addHabit` with Paywall presentation.
- **App Store Review Guideline 3.1.1 — In-App Purchase**: One-time non-consumable purchase (`com.zzoutuo.Glide.pro`) managed via StoreKit 2 (no third-party SDK required). Restore Purchases button present in Paywall and Settings.
- **App Store Review Guideline 4.0 — Design**: Minimum 7-day retention design (forgiveness mechanism) avoids the "abandonware" failure mode.
- **App Store Review Guideline 5.1.1 — Privacy**: CloudKit private database — data stays in user's iCloud, no analytics, no tracking, no third-party servers. Privacy Policy reflects this.

## Technical Architecture

- **Language**: Swift 5.9+
- **UI Framework**: SwiftUI (primary), `@Observable` macro (iOS 17+)
- **Data Persistence**: SwiftData (`@Model`) with automatic CloudKit sync via `ModelConfiguration(cloudKitDatabase: .automatic)`
- **Notifications**: `UserNotifications` framework with interactive notification actions (`CHECK_IN`, `SKIP_TODAY`, `SNOOZE`)
- **Widgets**: `WidgetKit` with App Intent-based interactive widgets (iOS 17+)
- **Haptics**: `UIKit` feedback generators wrapped in `HapticManager`
- **In-App Purchase**: StoreKit 2 (`Product`, `Transaction`) — no RevenueCat dependency (simplifies review, no SDK risk)
- **Minimum iOS**: 17.0

## Module Structure

```
Glide/
├── App/
│   ├── GlideApp.swift              # @main entry, ModelContainer setup
│   └── AppConfig.swift             # Constants, IAP product IDs
├── Models/
│   ├── Habit.swift                 # @Model Habit
│   ├── HabitEntry.swift            # @Model HabitEntry (intensity 0-5)
│   ├── Reminder.swift              # @Model Reminder
│   ├── HabitFrequency.swift        # Codable enum
│   └── DayCell.swift               # Value type for grid rendering
├── ViewModels/
│   ├── HabitViewModel.swift        # @Observable: habits, todayEntries, momentumGrids
│   ├── PurchaseViewModel.swift     # @Observable: isPro, purchase(), restore()
│   └── MomentumCalculator.swift    # Pure logic: 16-week grid + 28-day score
├── Views/
│   ├── Today/
│   │   ├── TodayView.swift         # Main screen: habit cards + progress
│   │   └── HabitCardView.swift     # 1-tap check-in card
│   ├── Momentum/
│   │   ├── MomentumGridView.swift  # 16-week grid (full)
│   │   └── MomentumThumbnail.swift # Compact grid for TodayView
│   ├── HabitDetail/
│   │   ├── HabitDetailView.swift   # Large grid + stats
│   │   └── StatsCardView.swift     # Total / Streak-equivalent / Best momentum
│   ├── AddHabit/
│   │   ├── AddHabitView.swift      # Template grid + custom form
│   │   ├── HabitTemplateStore.swift # 20+ preset templates
│   │   ├── IconPickerView.swift    # SF Symbol picker
│   │   └── ColorPickerRow.swift    # 8-color palette
│   ├── Intensity/
│   │   └── IntensityPickerView.swift # 0-5 selector (long-press triggered)
│   ├── Paywall/
│   │   └── PaywallView.swift       # $2.99 one-time offer
│   ├── Settings/
│   │   ├── SettingsView.swift      # About, restore, privacy, terms
│   │   └── AboutView.swift
│   └── Onboarding/
│       └── OnboardingView.swift   # Welcome + template selection
├── Services/
│   ├── HapticManager.swift         # Singleton: mediumImpact, success
│   ├── ReminderManager.swift       # UNUserNotificationCenter scheduling
│   ├── PurchaseManager.swift       # StoreKit 2 wrapper
│   ├── ExportManager.swift         # CSV/JSON/PDF export (premium)
│   ├── BiometricLock.swift         # LocalAuthentication (premium)
│   └── Color+Hex.swift             # Color(hex:) extension
└── Widgets/
    ├── GlideWidget.swift           # Timeline provider + view
    ├── GlideWidgetBundle.swift
    └── CheckInIntent.swift         # AppIntent for 1-tap widget check-in
```

## ⚠️ Feature Inventory (MANDATORY)

### Primary Features

| # | Feature | User Operation Flow | Data Input | Processing | Data Output | Persistence | Acceptance Criteria |
|---|---------|--------------------|------------|------------|-------------|-------------|---------------------|
| 1 | **1-tap Check-in** | 1. Open TodayView → 2. Tap habit card → 3. Card shows ✓, momentum grid today cell fills | Tap gesture on `HabitCardView` | `HabitViewModel.toggleCheckIn(habit)`: check if today's entry exists; if yes delete, if no create `HabitEntry(intensity: 5)` | Card state flips ✓; today cell in momentum grid turns habit color; widget updates; haptic `.medium` | `HabitEntry` (SwiftData) with `intensity=5`, `date=startOfDay(today)` | Tapping toggles state; momentum grid reflects today within 0.3s; widget reloads via `WidgetCenter.reloadAllTimelines()` |
| 2 | **0-5 Intensity Check-in** | 1. Long-press habit card → 2. `IntensityPickerView` sheet appears → 3. User selects 0–5 → 4. Tap Save | Long-press gesture; selected Int (0–5) | `HabitViewModel.checkInWithIntensity(habit, intensity:)`: delete existing today entry, insert new with chosen intensity | Card shows intensity badge (e.g., "3/5"); momentum grid today cell fills with opacity proportional to intensity; haptic `.success` | `HabitEntry` with `intensity` 0–5, optional `note` | Long-press opens sheet; selecting 3 fills cell at 70% opacity; selecting 0 marks as skipped (cell stays light grey, no streak break) |
| 3 | **Skip Today (Forgiveness)** | 1. Long-press card → 2. Tap "Skip Today" | Button tap | `HabitViewModel.skipToday(habit)`: create `HabitEntry(intensity: 0, note: "Skipped")` | Card shows "Skipped" label in muted tone; momentum grid today cell shows light grey; no red, no "broken" language | `HabitEntry` with `intensity=0`, `note="Skipped"` | Skipping does NOT break momentum score; next day shows "Yesterday is gone. Today is a fresh start." banner; no streak counter exists |
| 4 | **Momentum Grid (16-week)** | 1. Open `HabitDetailView` → 2. View 16-week × 7-day grid | View appears | `MomentumCalculator.buildGrid(habit, entries, weeks: 16)`: builds `[[DayCell]]`; computes `momentumScore` as 28-day weighted completion rate | Grid renders with intensity-based color opacity; today's cell outlined; future dates invisible | No persistence (computed from `HabitEntry` on demand) | Grid shows 16 weeks; today's cell highlighted with stroke; color opacity matches intensity (0=15%, 5=100%) |
| 5 | **Momentum Score** | 1. View any momentum grid header | Auto-computed | `MomentumCalculator.momentumScore(recentCells)`: `sum(intensity/5) / count * 100` over last 28 days, excluding future | Percentage displayed next to "Momentum" label | Computed | Score is 0–100; missing a day does NOT zero the score (only lowers it proportionally); score recovers as new days are logged |
| 6 | **Add Habit (Template)** | 1. Tap "+ Add Habit" → 2. Tap template (e.g., 💧 Drink Water) → 3. Habit created | Template selection | `HabitViewModel.addHabit(name:icon:color:frequency:)` from template defaults; check free-tier limit (3 habits) — if exceeded, present Paywall | New habit card appears in TodayView at bottom; haptic `.light` | `Habit` (SwiftData) with template's icon/color/frequency | Tapping template instantly creates habit; if 3 free habits exist, Paywall appears instead |
| 7 | **Add Habit (Custom)** | 1. Tap "+ Add Habit" → 2. Tap "Create Custom" → 3. Enter name, pick icon, color, frequency, reminder → 4. Tap Create | Text + SF Symbol + color + frequency + time | Same as #6 with custom values; reminder scheduled via `ReminderManager` | New habit card appears; reminder scheduled | All fields saved; reminder fires at chosen time; editing works |
| 8 | **Edit Habit** | 1. Tap habit card → 2. Tap "⋯" → 3. Edit fields → 4. Save | Edited fields | Update `Habit` properties; re-schedule reminders if time changed | Card updates in place; reminder rescheduled | `Habit` updated | Edits persist; reminder time change reschedules notification |
| 9 | **Archive Habit** | 1. Habit detail → ⋯ → Archive | Button tap | `HabitViewModel.archiveHabit(habit)`: set `archivedAt = Date()`; habit hidden from TodayView | Habit disappears from TodayView; appears in Settings > Archived | `Habit.archivedAt` set | Archived habits don't appear in TodayView; can be un-archived or deleted from Settings |
| 10 | **Delete Habit** | 1. Habit detail → ⋯ → Delete → Confirm | Confirmation | `HabitViewModel.deleteHabit(habit)`: cascade delete entries & reminders | Habit removed everywhere; widget reloads | `Habit` deleted (cascade) | All entries and reminders deleted with habit; TodayView updates immediately |
| 11 | **Habit Reminders** | 1. Add/edit habit → set reminder time | Time (hour:minute) | `ReminderManager.schedule(habit)`: create `UNCalendarNotificationTrigger` repeating weekly on active days; add `CHECK_IN`, `SKIP_TODAY`, `SNOOZE` action category | Notification fires at scheduled time with 3 action buttons | `Reminder` (SwiftData) + `UNUserNotificationCenter` | Notification fires at set time; tapping CHECK_IN creates entry; tapping SKIP creates intensity-0 entry; SNOOZE delays 15 min |
| 12 | **Interactive Home Screen Widget** | 1. Add Glide widget to home screen → 2. Tap habit icon in widget | Widget tap (App Intent) | `CheckInIntent.perform()`: toggle today's entry in shared App Group ModelContainer; reload widget timelines | Widget updates in place showing ✓; haptic via widget | Shared `App Group` ModelContainer (same SwiftData store) | Widget shows today's habits; tapping toggles check-in without opening app; widget updates within 1s |
| 13 | **iCloud Sync** | 1. Enable iCloud (automatic) → 2. Sign in on second device | Automatic (no user action) | SwiftData `ModelConfiguration(cloudKitDatabase: .automatic)` syncs `Habit` & `HabitEntry` to private CloudKit DB; conflict resolution: `latestModifiedAt` wins | Data appears on second device within seconds | CloudKit private database | Habit created on Device A appears on Device B; edits sync; offline changes sync when online |
| 14 | **One-time Purchase ($2.99)** | 1. Hit 3-habit limit → 2. Paywall appears → 3. Tap "Unlock for $2.99" → 4. Confirm with Face ID | Paywall button tap | `PurchaseManager.purchase()`: `Product.purchase()` via StoreKit 2; verify `Transaction`; set `isPro = true` | All premium features unlocked; "Thank you" confirmation; haptic `.success` | StoreKit 2 transaction; `UserDefaults` pro flag cache | Purchase unlocks unlimited habits; restore works on new device; free limit removed |
| 15 | **Restore Purchases** | 1. Settings → Restore Purchases | Button tap | `PurchaseManager.restore()`: `Transaction.currentEntitlements` lookup | If entitled: `isPro = true`, alert "Restored"; else alert "No purchases found" | StoreKit 2 transaction cache | Restore works after app reinstall; correct alert shown in both cases |
| 16 | **Free-tier Limit (3 habits)** | 1. Try adding 4th habit | Add habit attempt | `HabitViewModel.canAddHabit()`: `return isPro || habits.count < 3` | If not pro and count ≥ 3: present Paywall; else allow add | `UserDefaults`/StoreKit pro status | 4th add blocked by Paywall; after purchase, add succeeds |
| 17 | **Habit Templates (20+)** | 1. Add Habit view → template grid | Tap | `HabitTemplateStore.templates` returns preset array | Template grid shows 6–9 presets + "Create Custom" | Static array in `HabitTemplateStore.swift` | Tapping 💧 Drink Water creates habit with `drop.fill` icon, blue color, daily frequency |
| 18 | **Statistics** | 1. Habit detail → stats row | Auto-computed | `MomentumCalculator.stats(habit, entries:)`: totalCompletions, completionRate, averageIntensity, currentMomentum (consecutive logged days, NOT streak), bestMomentum | Three stat cards render | Computed | Total = count of entries with intensity > 0; completionRate = completions / scheduled days; currentMomentum = consecutive days with any entry (including intensity 0 skipped) |
| 19 | **Backfill Yesterday** | 1. Open app after missing a day → 2. Banner "Backfill Yesterday" → 3. Tap | Button tap | `HabitViewModel.backfill(habit, date: yesterday, intensity: 5)` | Yesterday's cell fills; momentum score updates | `HabitEntry` with yesterday's date | Banner only appears if yesterday has no entry; backfill creates entry dated yesterday; today remains unchanged |
| 20 | **Forgiveness Banner** | 1. Open app the day after a missed day | Auto-shown | Check if yesterday has no entry for any active habit; if so show banner | "Yesterday is gone. Today is a fresh start." + [Backfill] [Skip] | Computed | No red X, no "broken streak" language; banner is encouraging not punitive |
| 21 | **Onboarding (30s to first check-in)** | 1. First launch → 2. Welcome → 3. Pick template → 4. Tap to check in | First-launch detection | `UserDefaults.standard.bool(forKey: "hasCompletedOnboarding")` | Welcome screen → template grid → success animation → TodayView | `UserDefaults` flag | First launch only; subsequent launches skip; total ≤ 30 seconds |
| 22 | **Haptic Feedback** | 1. Any primary action | Automatic | `HapticManager.shared.mediumImpact()` / `.success()` | Tactile feedback | None | All check-in, save, skip, purchase actions trigger haptic |
| 23 | **Dark Mode** | 1. System dark mode toggle | Automatic | `Color(.systemBackground)` etc. adapt | UI switches to dark palette | None (system-driven) | All views render correctly in both modes; habit colors maintain contrast |
| 24 | **Data Export (Premium)** | 1. Settings → Export Data → 2. Choose CSV/JSON/PDF → 3. Share | Format selection | `ExportManager.export(habits, entries, format:)` → generate file → `UIActivityViewController` | Share sheet with file | None (file generated on demand) | CSV opens in Numbers; JSON valid; PDF readable; gated behind `isPro` |
| 25 | **Biometric Lock (Premium)** | 1. Settings → App Lock → enable | Toggle | `BiometricLock.enable()`: set `UserDefaults` flag; on app launch check & prompt `LAContext` | App locks on background; Face ID prompt on return | `UserDefaults` flag | Enabling requires Face ID; app locks when backgrounded; disabled removes flag |

### Sub-Features & Detail Interactions

| # | Parent Feature | Sub-Feature | Detail Description | Interaction Pattern |
|---|---------------|-------------|-------------------|--------------------|
| 1.1 | 1-tap Check-in | Toggle (un-check) | Tapping an already-checked-in card removes today's entry | Tap (same gesture toggles) |
| 2.1 | 0-5 Intensity | Note field | Optional text note attached to entry ("Felt great today") | Text field in intensity sheet |
| 4.1 | Momentum Grid | Tap cell | Tapping a past day's cell opens backfill sheet for that date | Tap on past cell |
| 4.2 | Momentum Grid | Horizontal scroll | Grid scrolls horizontally to show older weeks | Horizontal scroll |
| 6.1 | Add Habit Template | Long-press template | Preview template details before creating | Long-press on template cell |
| 7.1 | Add Habit Custom | Frequency picker | Daily / Weekly (select days) / Custom (X times/week) | Picker wheel / day toggles |
| 11.1 | Reminders | Multiple reminders (Premium) | Pro users can add multiple times per habit | "+ Add reminder" button in edit view |
| 14.1 | Purchase | Price anchor | Paywall shows "$2.99" struck-through next to "$4.99 competitor price" | Static display |
| 14.2 | Purchase | Social proof | "10,000+ users already upgraded" text | Static display |
| 14.3 | Purchase | Decoy option | Struck-through "$0.99/month" shown as decoy | Static display |
| 17.1 | Templates | Edit after creation | Templates are starting points; user can edit any field post-creation | Standard edit flow |
| 21.1 | Onboarding | Skip | User can skip template selection and start empty | "Skip" button |

### Cross-Feature Dependencies

| Dependency | Source Feature | Target Feature | Data Passed | Trigger Condition |
|------------|---------------|----------------|-------------|-------------------|
| Check-in → Momentum Grid | 1-tap Check-in (#1) | Momentum Grid (#4) | New `HabitEntry` | Check-in toggled |
| Check-in → Widget | 1-tap Check-in (#1) | Widget (#12) | Updated entries | Check-in toggled → `WidgetCenter.reloadAllTimelines()` |
| Check-in → Stats | 1-tap Check-in (#1) | Statistics (#18) | New entry | Check-in toggled |
| Add Habit → Today List | Add Habit (#6/#7) | TodayView | New `Habit` | Habit created |
| Add Habit → Free limit | Add Habit (#6/#7) | Free-tier Limit (#16) | `habits.count` | Add attempt when not pro |
| Free limit → Paywall | Free-tier Limit (#16) | Paywall (#14) | Paywall presentation trigger | Count ≥ 3 and not pro |
| Purchase → Free limit unlock | Paywall (#14) | Free-tier Limit (#16) | `isPro = true` | Purchase succeeds |
| Purchase → Premium features | Paywall (#14) | Export (#24), Biometric (#25), Multiple Reminders (#11.1) | `isPro = true` | Purchase succeeds |
| Reminder → Check-in (from notification) | Reminders (#11) | 1-tap Check-in (#1) | `habitID` from notification payload | User taps CHECK_IN action |
| Backfill → Momentum | Backfill Yesterday (#19) | Momentum Grid (#4) | Yesterday's `HabitEntry` | Backfill confirmed |
| iCloud Sync → All views | iCloud Sync (#13) | All list/grid views | Synced `Habit`/`HabitEntry` | Remote change arrives |

**⚠️ VERIFICATION CHECK**: 25 primary features listed. Cross-referenced against guide sections 2.1–2.4 (user flows), 3.1–3.5 (data flows), 4.1–4.6 (code), 6.4 (UI), 7.2 (differentiators). All guide-described behaviors mapped. ✅ MATCH.

## ⚠️ Data Flow Diagram (MANDATORY)

### Feature 1: 1-tap Check-in
```
User Input
└── Tap on HabitCardView
     │
ViewModel Processing
└── HabitViewModel.toggleCheckIn(habit)
   ├── Check todayEntries[habit.id]
   ├── If exists → modelContext.delete(entry); todayEntries.removeValue
   └── If absent → new HabitEntry(habitID, date: startOfDay(today), intensity: 5)
                  → modelContext.insert(entry); todayEntries[id] = entry
       │
Model/Persistence
└── SwiftData ModelContext.save()
   └── CloudKit (automatic, async) syncs to private DB
       │
Display Output
└── TodayView card flips to ✓ state
   ├── Momentum grid today cell → habitColor (100% opacity)
   ├── WidgetCenter.reloadAllTimelines() → widget updates within 1s
   ├── HapticManager.shared.mediumImpact()
   └── ReminderManager.cancelNextReminder(habit) (optional)
```

### Feature 2: 0-5 Intensity Check-in
```
User Input
└── Long-press HabitCardView → sheet appears → select 0–5 → Save
     │
ViewModel Processing
└── HabitViewModel.checkInWithIntensity(habit, intensity: i)
   ├── Delete existing today entry (if any)
   ├── Insert new HabitEntry(habitID, date: today, intensity: i, note: note)
   └── save()
       │
Model/Persistence
└── HabitEntry with intensity = i (0..5)
   └── CloudKit sync
       │
Display Output
└── Card shows "i/5" badge (if i in 1..4); ✓ if i = 5; "Skipped" if i = 0
   ├── Momentum grid today cell opacity = i/5 * 100%
   └── HapticManager.shared.success()
```

### Feature 4: Momentum Grid
```
User Input
└── Navigate to HabitDetailView
     │
ViewModel Processing
└── MomentumCalculator.buildGrid(habit, entries, weeks: 16)
   ├── Compute gridStartDate (16 weeks ago, Sunday-aligned)
   ├── Filter entries ≥ gridStartDate
   ├── Build entryDict: [startOfDay(date): intensity]
   ├── For each (week, day): DayCell(date, intensity, isToday, isFuture)
   └── Compute momentumScore: sum(intensity/5) / count * 100 over last 28 days
       │
Model/Persistence
└── Read-only: fetches HabitEntry (no writes)
       │
Display Output
└── MomentumGridView renders 16×7 cells
   ├── Cell fill: habitColor.opacity(intensity/5)
   ├── Today: stroke border
   └── Future dates: hidden (opacity 0.05)
```

### Feature 11: Habit Reminders
```
User Input
└── AddHabitView → Reminder time picker → Save
     │
ViewModel Processing
└── ReminderManager.schedule(habit)
   ├── Build UNNotificationCategory with CHECK_IN, SKIP_TODAY, SNOOZE actions
   ├── For each active day: UNCalendarNotificationTrigger(dateComponents, repeats: true)
   └── UNUserNotificationCenter.add(request)
       │
Model/Persistence
└── Reminder (SwiftData) + UNUserNotificationCenter
       │
Display Output
└── Notification fires at scheduled time
   ├── User taps CHECK_IN → App delegate creates HabitEntry(intensity: 5) in background
   ├── User taps SKIP_TODAY → Creates HabitEntry(intensity: 0, note: "Skipped")
   └── User taps SNOOZE → Reschedules 15 min later
```

### Feature 12: Interactive Widget
```
User Input
└── Tap habit icon in home screen widget
     │
App Intent Processing
└── CheckInIntent.perform()
   ├── Access shared App Group ModelContainer
   ├── Toggle today's HabitEntry for the habitID
   ├── Save context
   └── WidgetCenter.reloadAllTimelines()
       │
Model/Persistence
└── Shared SwiftData store via App Group
       │
Display Output
└── Widget timeline reloads → shows ✓ on tapped habit
   └── App's TodayView reflects change when next opened
```

### Feature 13: iCloud Sync
```
Device A: HabitEntry created
     │
SwiftData detects change
     │
CloudKit sync engine (background)
├── Upload to private CloudKit DB
├── CKRecord metadata
└── Push CKNotification to Device B
     │
Device B receives push
     │
SwiftData merges change
├── Conflict resolution: latest timestamp wins
└── @Observable triggers UI update on Device B
```

### Feature 14: One-time Purchase
```
User Input
└── Tap "Unlock for $2.99" in PaywallView
     │
ViewModel Processing
└── PurchaseManager.purchase()
   ├── Product.products(for: [IAPConfig.productID])
   ├── product.purchase()
   ├── Verify Transaction (StoreKit 2 JWS)
   └── isPro = true (persisted via UserDefaults cache + StoreKit authoritative)
       │
Model/Persistence
└── StoreKit 2 transaction (server-side, restorable)
       │
Display Output
└── Paywall dismisses with "Thank you!" toast
   ├── All features unlocked immediately
   └── HapticManager.shared.success()
```

**⚠️ VERIFICATION CHECK**: 7 data flows documented covering all primary user journeys (check-in, intensity, grid, reminders, widget, sync, purchase). ✅ COMPLETE.

## Implementation Flow

1. **Project Setup** (PHASE 2): Configure Bundle ID `com.zzoutuo.Glide`, set min iOS 17.0, generate app icon, configure capabilities (CloudKit + iCloud + Push + App Groups + Widgets)
2. **Pricing Setup** (PHASE 3): Define IAP product `com.zzoutuo.Glide.pro` ($2.99 non-consumable); create `price.md`
3. **Code Generation** (PHASE 4+5):
   - Models (`Habit`, `HabitEntry`, `Reminder`, `HabitFrequency`)
   - ViewModels (`HabitViewModel`, `PurchaseViewModel`, `MomentumCalculator`)
   - Views (TodayView, MomentumGridView, AddHabitView, IntensityPickerView, PaywallView, SettingsView, OnboardingView)
   - Services (`HapticManager`, `ReminderManager`, `PurchaseManager`, `ExportManager`, `BiometricLock`, `Color+Hex`)
   - Widget Extension (`GlideWidget`, `GlideWidgetBundle`, `CheckInIntent`)
4. **Build & Test** (PHASE 6): Build for iPhone simulator (iPhone 16, iOS 18), verify launch, run all flows
5. **GitHub Push** (PHASE 6): Create repo `Glide`, push via SSH
6. **Policy Pages** (PHASE 7): Deploy Privacy + Terms + Support to GitHub Pages
7. **ASO Keytext** (PHASE 8): Optimize title/subtitle/keywords
8. **Manual Config Checklist** (PHASE 8.5): Document remaining manual configurations

## UI/UX Design Specifications

### Color Scheme (Light Mode)
- Background: `#F5F5F7` (Apple light grey)
- Card: `#FFFFFF`
- Primary Text: `#000000`
- Secondary Text: `#86868B`
- Accent (Blue): `#007AFF`
- Success: `#34C759`
- Warning: `#FF9500`

### Color Scheme (Dark Mode)
- Background: `#000000`
- Card: `#1C1C1E`
- Primary Text: `#FFFFFF`
- Secondary Text: `#86868B`
- Accent (Blue): `#0A84FF`
- Success: `#30D158`
- Warning: `#FF9F0A`

### Habit Palette (user-selectable, 8 colors)
Blue `#007AFF` · Green `#34C759` · Orange `#FF9500` · Pink `#FF2D55` · Purple `#AF52DE` · Teal `#5AC8FA` · Indigo `#5856D6` · Red `#FF3B30`

### Typography (SF Pro, system fonts)
- Large Title: 34pt Bold
- Title 1: 28pt Bold
- Title 2: 22pt Bold
- Headline: 17pt Semibold
- Body: 17pt Regular
- Caption: 12pt Regular

### Layout
- Large Title navigation pattern (Apple standard)
- Card-based list with 16pt horizontal padding
- 8pt spacing between cards
- 12pt × 12pt momentum grid cells, 2pt spacing

### Animations
- Check-in: water-ripple扩散 (0.3s) + haptic
- Momentum grid today cell: scale 1.0 → 1.1 → 1.0 (0.5s spring)
- Page transitions: `.easeInOut(duration: 0.2)`
- List inserts: slide-in from top
- Sheet: `.medium` detent

## Code Generation Rules

- **Architecture**: MVVM + `@Observable` (iOS 17+) — Views render only; logic in ViewModel
- **Persistence**: SwiftData (`@Model`), no CoreData; CloudKit auto-sync
- **Primary keys**: UUID, never Int
- **UI**: 100% SwiftUI; UIKit only for haptics and notifications
- **Strings**: `LocalizedStringResource` for all user-facing text (English only for MVP)
- **Lists**: `LazyVStack` / `LazyHGrid` for performance
- **Animations**: `.easeInOut(duration: 0.2)` default
- **Haptics**: All primary buttons trigger haptic feedback
- **Comments**: None unless WHY is non-obvious (per AGENTS.md convention)
- **Licensing**: Original template (TeymiaHabit MIT) credit retained in repo README; new code is proprietary

## Build & Deployment Checklist

- [ ] Xcode project configured: Bundle ID `com.zzoutuo.Glide`, iOS 17.0+
- [ ] App icon generated (1024×1024, all sizes)
- [ ] Capabilities enabled: iCloud (CloudKit), Push Notifications, App Groups, Widget Extension
- [ ] IAP product `com.zzoutuo.Glide.pro` created in App Store Connect ($2.99, non-consumable)
- [ ] StoreKit 2 configuration file for local testing
- [ ] Build succeeds on iPhone 16 simulator (iOS 18)
- [ ] Build succeeds on iPad Pro 13-inch simulator
- [ ] All 25 features verified in simulator
- [ ] Code pushed to GitHub `asunnyboy861/Glide`
- [ ] Privacy Policy, Terms, Support pages deployed to GitHub Pages
- [ ] ASO keytext.md created (confidential — not pushed)
- [ ] Manual configuration checklist (capabilities.md) finalized
- [ ] App Store Connect metadata: title, subtitle, keywords, screenshots
- [ ] TestFlight beta test
- [ ] App Store submission

## App Store Metadata Reference

- **App Name**: Glide (5 chars — fits all icon sizes)
- **Subtitle**: Habit Tracker, No Streaks
- **Primary Category**: Health & Fitness
- **Secondary Category**: Productivity
- **Content Rating**: 4+
- **Pricing**: Free with In-App Purchase ($2.99 one-time)
- **Keywords (ASO-optimized, ≤100 chars)**: TBD in PHASE 8

## Reference Project

- **Base template**: https://github.com/amangeldybaiserkeev/TeymiaHabit (MIT License — permits commercial use with attribution)
- **Note**: Glide is a clean-room reimplementation inspired by TeymiaHabit's architecture, with the streak system removed and the intensity scale added. No code is copied verbatim. The MIT credit is retained in the repo README per license requirements.

---

**End of us.md** — This document is the authoritative specification for code generation in PHASE 4+5.
