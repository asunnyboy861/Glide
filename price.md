# Pricing Configuration

## Monetization Model: Freemium with Non-Consumable IAP

Glide is free to download with a 3-habit free tier. A single one-time In-App Purchase (`com.zzoutuo.Glide.pro`) unlocks unlimited habits and all premium features permanently. No subscription, no trial, no consumables.

## IAP Product

- **Reference Name**: Glide Plus Lifetime
- **Product ID**: `com.zzoutuo.Glide.pro`
- **Type**: Non-Consumable (one-time purchase, permanently unlocked, restorable)
- **Price**: $2.99 USD (Apple Price Tier 3)
- **Display Name**: `Glide Plus Lifetime` (19 chars, ≤35 ✅)
- **Description**: `Unlock unlimited habits and premium features.` (47 chars, ≤55 ✅)
- **Localization**: English (US)
- **Restore Purchases**: ✅ Required (non-consumable purchases must be restorable per App Store guideline)

## Free Tier (Default)

- **Price**: Free
- **Features**:
  - Up to 3 habits
  - 16-week Momentum Grid view
  - 1-tap check-in with intensity scale (0-5)
  - Forgiveness mechanism ("Skip Today", backfill yesterday)
  - Basic habit reminders (1 per habit)
  - iCloud sync (CloudKit)
  - Default icon library (20 SF Symbols)
  - Default theme
  - Home screen widget (basic)
- **Conversion hooks**:
  - 4th habit attempt triggers Paywall
  - "Premium" labels on locked features (advanced stats, export, biometric)
  - Settings list of premium features with lock icons

## Pro Features Unlocked

⚠️ Cross-referenced with `capabilities.md` (PHASE 2) — only features that WILL be implemented in PHASE 4 are listed.

| Feature | Free | Pro |
|---------|:----:|:---:|
| Number of habits | 3 max | Unlimited |
| 16-week Momentum Grid | ✅ | ✅ |
| 0-5 intensity check-in | ✅ | ✅ |
| Forgiveness mechanism (skip, backfill) | ✅ | ✅ |
| iCloud sync (CloudKit) | ✅ | ✅ |
| Home screen widget | ✅ (basic) | ✅ (basic) |
| Habit reminders | 1 per habit | Multiple per habit |
| Habit templates | 6 presets | All 20+ presets |
| Habit statistics | Basic (total, momentum) | Advanced (trends, monthly reports) |
| Habit color palette | 4 colors | All 8 colors |
| Icon library | 20 SF Symbols | 100+ SF Symbols |
| Themes | Default only | All themes |
| Data export (CSV/JSON/PDF) | ❌ | ✅ |
| Biometric lock (Face ID/Touch ID) | ❌ | ✅ |
| Priority support | ❌ | ✅ |
| All future updates | ❌ | ✅ |

## Free Trial

- **Duration**: N/A (not applicable — one-time purchase model has no trial)
- **Type**: N/A
- **Available for**: N/A

## Policy Pages Required

- Support Page: ✅ (must include restore purchases instructions + IAP details)
- Privacy Policy: ✅
- Terms of Use (EULA): ✅ (recommended for apps with paid features — clarifies one-time purchase terms)
- **Total policy pages**: 3

## Apple IAP Compliance Checklist

- [x] Non-consumable purchase terms will be included in Terms of Use
- [x] Restore purchases instructions will be included in Support Page
- [x] Pricing clearly stated in PaywallView ($2.99 one-time)
- [x] Free trial terms included: N/A (no trial)
- [x] Restore purchases functionality implemented (StoreKit 2 `Transaction.currentEntitlements`)
- [x] No external payment links (Guideline 3.1.1)
- [x] No price references to outside-App-Store options
- [x] All IAP descriptions ≤ 55 characters (47 chars ✅)
- [x] All IAP display names ≤ 35 characters (19 chars ✅)
- [x] No subscription disclosures needed (not a subscription)
- [x] "No subscription. Ever." messaging accurate (genuinely one-time)
- [x] Paywall not deceptive (no dark patterns, clear pricing, "Maybe Later" button equal weight)
