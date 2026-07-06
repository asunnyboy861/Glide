# Capabilities Configuration

## Analysis

Based on operation guide (`TR-20260706-习惯打卡器操作指南.MD`) and `us.md` feature inventory:

| Detected Requirement | Source Keyword |
|----------------------|----------------|
| iCloud sync | "iCloud 同步", "CloudKit", "SwiftData 自动同步" |
| Habit reminders (notifications) | "智能通知调度", "UNUserNotificationCenter", "CHECK_IN action" |
| Interactive widget (shared data) | "交互式小组件", "App Intent", "WidgetKit" |
| Background remote notifications | "CloudKit 推送 CKNotification", "remote-notification" |
| In-App Purchase | "一次性买断 $2.99", "RevenueCat" (we use StoreKit 2 instead) |

## Auto-Configured Capabilities

| Capability | Status | Method | Configuration |
|------------|--------|--------|---------------|
| iCloud (CloudKit) | ✅ Configured | Entitlements file | `com.apple.developer.icloud-container-identifiers = ["iCloud.com.zzoutuo.Glide"]`, `com.apple.developer.icloud-services = ["CloudKit"]` |
| Push Notifications | ✅ Configured | Entitlements file + Info.plist | `aps-environment = "development"` (entitlements), `UIBackgroundModes = "remote-notification"` (Info.plist) |
| App Groups | ✅ Configured | Entitlements file | `com.apple.developer.appgroups = ["group.com.zzoutuo.Glide"]` |
| Background Modes | ✅ Configured | Info.plist | `UIBackgroundModes = "remote-notification"` |
| In-App Purchase | ✅ Configured (capability) | StoreKit 2 native | No entitlement required for non-consumable purchases via StoreKit 2; IAP product `com.zzoutuo.Glide.pro` to be created in App Store Connect (PHASE 3 / manual) |

## Manual Configuration Required

| Capability | Status | Steps | Impact if Skipped |
|------------|--------|-------|-------------------|
| CloudKit Container | ⏳ Pending | 1. Sign in to Apple Developer Portal → Identifiers → iCloud Containers → Create `iCloud.com.zzoutuo.Glide`<br>2. Assign container to App ID `com.zzoutuo.Glide`<br>3. Re-generate provisioning profile | App still works with local SwiftData storage — iCloud sync disabled until configured. Graceful degradation: `ModelConfiguration` falls back to local-only when CloudKit container unavailable. |
| App Group | ⏳ Pending | 1. Apple Developer Portal → Identifiers → App Groups → Create `group.com.zzoutuo.Glide`<br>2. Assign to App ID `com.zzoutuo.Glide`<br>3. Re-generate provisioning profile | App still works — only the home screen widget cannot share data with the main app. Widget shows static placeholder until App Group is configured. |
| IAP Product | ⏳ Pending | 1. App Store Connect → My Apps → Glide → In-App Purchases → Create Non-Consumable<br>2. Product ID: `com.zzoutuo.Glide.pro`<br>3. Price: $2.99 USD (Price Tier 3)<br>4. Reference Name: "Glide Plus Lifetime"<br>5. Add localized description | Free tier (3 habits) fully functional. Purchase button shows "Unavailable in sandbox" until product is approved. |
| StoreKit Configuration (local testing) | ✅ Auto-configurable in PHASE 4 | `Glide.storekit` configuration file with `com.zzoutuo.Glide.pro` product will be created during code generation for sandbox testing. | — |

## No Configuration Needed

- **HealthKit**: Guide explicitly says no HealthKit integration
- **Sign in with Apple**: No auth features
- **Location Services**: No location features
- **Camera / Photo Library**: No camera features
- **Siri / SiriKit**: No Siri integration
- **Apple Watch**: No watch app (MVP)
- **Maps**: No map features

## Verification

- **Build succeeded after configuration**: ✅ (Build SUCCEEDED in 3.2s on iPhone 16 simulator)
- **All entitlements correct**: ✅ (`Glide/Glide.entitlements` referenced via `CODE_SIGN_ENTITLEMENTS`)
- **Info.plist entries correct**: ✅ (`INFOPLIST_KEY_UIBackgroundModes = "remote-notification"` added)

## Files Modified

| File | Change |
|------|--------|
| `Glide/Glide.entitlements` | Created with iCloud, Push, App Groups keys |
| `Glide.xcodeproj/project.pbxproj` | Added `CODE_SIGN_ENTITLEMENTS` and `INFOPLIST_KEY_UIBackgroundModes` to Glide target Debug & Release configs |
| `Glide/Assets.xcassets/AppIcon.appiconset/icon_1024.png` | Generated app icon (1024×1024) |
| `Glide/Assets.xcassets/AppIcon.appiconset/Contents.json` | Added `filename: "icon_1024.png"` to universal/ios 1024x1024 slot |

## Graceful Degradation Guarantee

Per the auto-configure-first principle, the app MUST work without manual configuration. The generated Swift code (PHASE 4+5) will:

- **If CloudKit container unavailable**: SwiftData `ModelConfiguration(cloudKitDatabase: .automatic)` silently falls back to local-only storage. iCloud sync resumes automatically once container is registered.
- **If App Group unavailable**: Main app works fully; widget extension cannot share data and shows a "Open Glide to set up" placeholder.
- **If IAP product not approved**: Free tier (3 habits) fully functional. Paywall shows product "Unavailable in sandbox" — handled gracefully with `Product.products(for:)` returning empty array.

This ensures the app is **fully functional for the free-tier experience** immediately after code generation, with premium features activating as manual configuration completes.
