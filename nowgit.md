# Git Repositories

## Main App (iOS Application)

| Item | Value |
|------|-------|
| **Repository Name** | Glide |
| **Git URL** | git@github.com:asunnyboy861/Glide.git |
| **Repo URL** | https://github.com/asunnyboy861/Glide |
| **Visibility** | Public |
| **Primary Language** | Swift |
| **Default Branch** | main |
| **GitHub Pages** | ✅ Active (deployed from `/docs` folder) |

## Policy Pages (Deployed from Main Repository /docs)

| Page | URL | Status |
|------|-----|--------|
| Landing Page | https://asunnyboy861.github.io/Glide/ | ✅ Active |
| Support | https://asunnyboy861.github.io/Glide/support.html | ✅ Active |
| Privacy Policy | https://asunnyboy861.github.io/Glide/privacy.html | ✅ Active |
| Terms of Use | https://asunnyboy861.github.io/Glide/terms.html | ✅ Active |

## Repository Structure

```
Glide/
├── Glide/                          # iOS App Source Code
│   ├── Glide.xcodeproj/           # Xcode Project
│   ├── Glide/                     # Swift Source Files
│   │   ├── App/                   # AppConfig, GlideApp
│   │   ├── Models/                # Habit, HabitEntry, Reminder, etc.
│   │   ├── Services/               # PurchaseManager, ReminderManager, etc.
│   │   ├── ViewModels/             # HabitViewModel, MomentumCalculator
│   │   ├── Views/                  # Today, Momentum, Intensity, AddHabit, etc.
│   │   ├── Widgets/                # GlideWidget, CheckInIntent
│   │   ├── ContentView.swift       # Router (Onboarding/Today/LockScreen)
│   │   └── Glide.entitlements      # iCloud, App Groups, Push
│   ├── GlideTests/
│   ├── GlideUITests/
│   ├── Glide.storekit              # StoreKit Configuration (IAP testing)
│   ├── us.md                      # Development Guide (PHASE 1)
│   ├── capabilities.md             # Capabilities Configuration (PHASE 2)
│   ├── icon.md                    # App Icon Documentation (PHASE 2)
│   ├── price.md                   # Pricing Configuration (PHASE 3)
│   ├── improvement_plan_1.md       # Code Gen Improvement Plan (PHASE 4+5)
│   └── nowgit.md                  # This file
├── docs/                          # Policy Pages (PHASE 7 - to be created)
├── .github/workflows/             # GitHub Actions (PHASE 7 - to be created)
├── .gitignore
├── keytext.md                    # ⚠️ EXCLUDED from repo (.gitignore — confidential ASO strategy)
└── COMPETITOR_REPORT.md          # ⚠️ EXCLUDED from repo (.gitignore — confidential competitor analysis)
```

## Build Verification

| Platform | Build | Run Test |
|----------|:-----:|:--------:|
| iPhone 16 (iOS 18.4) | ✅ | ✅ |
| iPad Pro 13-inch (M5) (iOS 26.4) | ✅ | ✅ |

## IAP Product

| Field | Value |
|-------|-------|
| Product ID | com.zzoutuo.Glide.pro |
| Type | Non-Consumable |
| Price | $2.99 |
| Display Name | Glide Plus Lifetime |
| Description | Unlock unlimited habits and premium features. |
| StoreKit Config | Glide.storekit (for local testing) |
