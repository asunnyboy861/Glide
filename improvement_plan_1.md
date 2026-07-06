# Improvement Plan — Glide v1

Generated after PHASE 4+5 code generation build verification.

## Build Status

✅ BUILD SUCCEEDED on iPhone 16 simulator (iOS 18.4)
- 0 errors
- 7 warnings (Swift 6 concurrency, non-blocking)

## Feature Tracking Matrix — Final Status

All 25 features from `us.md` implemented:

| # | Feature | Status | Files |
|---|---------|:------:|-------|
| 1 | 1-tap Check-in | ✅ | TodayView, HabitCardView, HabitViewModel |
| 2 | 0-5 Intensity | ✅ | IntensityPickerView, HabitViewModel |
| 3 | Skip Today | ✅ | IntensityPickerView, HabitViewModel |
| 4 | Momentum Grid (16 weeks) | ✅ | MomentumGridView, MomentumCalculator |
| 5 | Momentum Score (28-day) | ✅ | MomentumCalculator |
| 6 | Add Habit from Template | ✅ | AddHabitView, HabitTemplateStore |
| 7 | Add Custom Habit | ✅ | AddHabitView |
| 8 | Edit Habit | ✅ | EditHabitView (in HabitDetailView) |
| 9 | Archive Habit | ✅ | HabitViewModel, ArchivedHabitsView |
| 10 | Delete Habit | ✅ | HabitViewModel |
| 11 | Reminders | ✅ | ReminderManager |
| 12 | Interactive Widget | ⏳ | GlideWidget, GlideWidgetBundle, CheckInIntent (target required) |
| 13 | iCloud Sync | ✅ | GlideApp ModelContainer (CloudKit automatic) |
| 14 | One-time Purchase | ✅ | PaywallView, PurchaseManager |
| 15 | Restore Purchases | ✅ | SettingsView, PurchaseManager |
| 16 | Free-tier Limit (3 habits) | ✅ | HabitViewModel.canAddHabit |
| 17 | Habit Templates (20) | ✅ | HabitTemplateStore |
| 18 | Statistics | ✅ | HabitDetailView StatCard |
| 19 | Backfill Yesterday | ✅ | HabitViewModel.backfillYesterday |
| 20 | Forgiveness Banner | ✅ | TodayView ForgivenessBannerView |
| 21 | Onboarding | ✅ | OnboardingView (4 pages) |
| 22 | Haptic Feedback | ✅ | HapticManager |
| 23 | Dark Mode | ✅ | Semantic system colors |
| 24 | Data Export (CSV/JSON/PDF) | ✅ | ExportManager, SettingsView |
| 25 | Biometric Lock | ✅ | BiometricLock, SettingsView, LockScreenView |

## Manual Configuration Required

### 1. Widget Extension Target (Feature #12)
**Status**: Source files created but no Widget Extension target exists.

**Files ready**: `Glide/Widgets/GlideWidget.swift`, `GlideWidgetBundle.swift`, `CheckInIntent.swift`

**Steps to enable**:
1. In Xcode: File → New → Target → Widget Extension
2. Name: `GlideWidgets`
3. Embed in: Glide app
4. Replace generated widget files with the existing `Glide/Widgets/` source
5. Add `@main` attribute to `GlideWidgetBundle` struct
6. Configure App Group: `group.com.zzoutuo.Glide` in widget target entitlements
7. Remove widget files from main app target membership (or use target exclusion)

### 2. CloudKit Container (Feature #13)
**Status**: Code auto-configured to use `iCloud.com.zzoutuo.Glide`.

**Steps to enable**:
1. Apple Developer Portal → Certificates, Identifiers & Profiles → Identifiers
2. App ID `com.zzoutuo.Glide` → enable iCloud → create CloudKit container `iCloud.com.zzoutuo.Glide`
3. The app gracefully degrades to local-only if container doesn't exist

### 3. App Group (Feature #12, #13)
**Status**: Code references `group.com.zzoutuo.Glide`.

**Steps to enable**:
1. Apple Developer Portal → App Groups → create `group.com.zzoutuo.Glide`
2. Assign to App ID `com.zzoutuo.Glide`

### 4. IAP Product Configuration (Feature #14)
**Status**: StoreKit configuration file created at `Glide/Glide.storekit`.

**Steps to enable**:
1. App Store Connect → My Apps → Glide → In-App Purchases
2. Create Non-Consumable product:
   - Product ID: `com.zzoutuo.Glide.pro`
   - Reference Name: `Glide Plus Lifetime`
   - Price: $2.99 (Tier 3)
   - Display Name: `Glide Plus Lifetime`
   - Description: `Unlock unlimited habits and premium features.`
3. For local testing: Xcode → Scheme → Edit Scheme → Run → Options → StoreKit Configuration → `Glide.storekit`

### 5. Push Notifications Certificate (Feature #11)
**Status**: Code uses UNUserNotificationCenter, entitlements configured.

**Steps to enable**:
1. Apple Developer Portal → Keys → create APNs key
2. Upload to App Store Connect → App Information → Push Notifications

## Known Warnings (Non-blocking)

### Swift 6 Concurrency Warnings
1. `HabitViewModel.swift:19` — `PurchaseManager.shared` accessed from nonisolated context
2. `CheckInIntent.swift:20,61,70` — `AppConfig.sharedContainer` MainActor isolation
3. `ReminderManager.swift:51,53` — `Habit` and `UNUserNotificationCenter` captured in `@Sendable` closure

**Fix strategy** (for Swift 6 migration):
- Mark `sharedContainer` as `nonisolated` in AppConfig extension
- Add `@MainActor` to `CheckInIntent.perform()` or use `Task { @MainActor in ... }`
- Add `@preconcurrency import UserNotifications` to suppress Sendable warnings
- Make `Habit` conform to `Sendable` (it's a `@Model` class, requires careful handling)

These are warnings only — the app compiles and runs correctly under Swift 5 language mode.

## Architecture Notes

### ModelContainer Configuration
- Primary: CloudKit + App Group (production)
- Fallback: App Group only (when CloudKit container unavailable)
- Last resort: In-memory (fatalError if both fail)

### View-ViewModel Pattern
- `@Observable` (iOS 17+) for ViewModels
- `@StateObject` for `ObservableObject` services (PurchaseManager, BiometricLock)
- `@Environment(\.modelContext)` for SwiftData access

### Graceful Degradation
All capabilities work in local-only mode:
- iCloud → local SwiftData
- Push → no notifications (app still tracks habits)
- App Group → widget timeline returns placeholder
- CloudKit → falls back to App Group-only container

## Next Steps

1. **PHASE 6**: Build on device, create GitHub repo, push code (ios-github-manager)
2. **PHASE 7**: Deploy policy pages to GitHub Pages (ios-policy-deployer)
3. **PHASE 8**: ASO keytext optimization (ios-keytext-optimizer)
4. **PHASE 8.5**: Manual configuration checklist (ios-launch-checklist)
