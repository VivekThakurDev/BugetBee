# 🐝 BudgetBee — Budget & Finance Tracker

> A modern, offline-first personal finance app built with Flutter for students and office workers targeting Android.

[![Flutter](https://img.shields.io/badge/Flutter-3.38-blue?logo=flutter)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3.10-blue?logo=dart)](https://dart.dev)

[![License](https://img.shields.io/badge/License-MIT-green)](LICENSE)

---

## 📋 Overview

BudgetBee helps you track daily income and expenses, set monthly category budgets, and visualize your spending habits — all without needing an internet connection or sign-up.

**Target Audience:** Students & Office Workers  
**Platform:** Android  
**Storage:** Offline-first (Hive local database)  
**State Management:** Riverpod

---

## ✨ Features

| Feature | Description |
|---|---|
| 📊 Dashboard | Balance overview with income/expense summary cards |
| ➕ Add Transaction | Log income or expense with category, date, amount |
| 📋 Transactions List | Search, filter (All/Income/Expense), swipe to delete |
| 📈 Statistics | Weekly bar chart + category spending breakdown |
| 🎯 Budget Tracker | Per-category monthly budgets with progress bars |
| 👤 Profile | Change name, emoji avatar, view lifetime stats |
| 🌊 Onboarding | 3-slide animated onboarding with name setup |
| 💾 Offline | All data stored locally — no internet needed |

---

## 🎨 Design

Inspired by the [FinWise Finance UI Kit](https://www.figma.com/community/) on Figma.

| Token | Value |
|---|---|
| Primary Color | `#00D09E` (Caribbean Green) |
| Dark Accent | `#0E3E3E` |
| Background | `#F5F5F5` |
| Typography | Poppins (Google Fonts) |
| Corner Radius | 16–24px |

---

## 🗂️ Project Structure

```
lib/
├── main.dart                        # Entry point (Hive init, ProviderScope)
├── app.dart                         # MaterialApp + AppTheme
│
├── core/
│   ├── theme/
│   │   ├── app_colors.dart          # Brand color constants
│   │   ├── app_text_styles.dart     # Poppins text styles
│   │   └── app_theme.dart           # Material 3 ThemeData
│   └── utils/
│       ├── currency_formatter.dart  # ₹ Indian Rupee formatter
│       └── date_formatter.dart      # Relative date formatting
│
├── models/
│   ├── transaction.dart             # Hive model (typeId: 0)
│   ├── transaction.g.dart           # Hive generated adapter
│   ├── budget.dart                  # Hive model (typeId: 1)
│   ├── budget.g.dart                # Hive generated adapter
│   └── category.dart                # Static category definitions
│
├── services/
│   └── hive_service.dart            # CRUD for Hive boxes
│
├── providers/
│   ├── transaction_provider.dart    # Riverpod: TX state + computed stats
│   ├── budget_provider.dart         # Riverpod: Budget CRUD
│   └── profile_provider.dart        # Riverpod: Name, emoji, onboarding flag
│
└── screens/
    ├── main_shell.dart              # Bottom nav shell (4 tabs + FAB)
    ├── splash/splash_screen.dart
    ├── onboarding/onboarding_screen.dart
    ├── home/home_screen.dart
    ├── transactions/transactions_screen.dart
    ├── add_transaction/add_transaction_screen.dart
    ├── statistics/statistics_screen.dart
    ├── budget/budget_screen.dart
    └── profile/profile_screen.dart
```

---

## 📦 Dependencies

```yaml
google_fonts: ^6.2.1       # Poppins typography
gap: ^3.0.1                # Layout spacing
flutter_animate: ^4.5.2    # Smooth animations
iconsax_flutter: ^1.0.0    # Modern icons
flutter_riverpod: ^2.6.1   # State management
hive_flutter: ^1.1.0       # Local NoSQL database
fl_chart: ^0.70.2          # Bar + line charts
intl: ^0.20.2              # Currency & date formatting
uuid: ^4.5.1               # Unique IDs
shared_preferences: ^2.3.5 # User profile persistence
```

---

## 🚀 Getting Started

### Prerequisites
- Flutter SDK 3.x
- Android Studio / VS Code
- Android emulator or device (Android 6.0+)

### Run

```bash
# Install dependencies
flutter pub get

# Run in debug mode
flutter run

# Build release APK (arm64)
flutter build apk --release --target-platform android-arm64

# Build for Play Store
flutter build appbundle --release
```

---

## 🏗️ Architecture

```
UI Layer (Screens)
      ↓
State Layer (Riverpod Providers)
      ↓
Service Layer (HiveService)
      ↓
Storage Layer (Hive Boxes — on device)
```

---

## 📊 Data Models

### Transaction
```dart
Transaction { id, title, amount, isIncome, categoryId, date, note }
```

### Budget
```dart
Budget { id, categoryId, limit, month, year }
```

**Expense Categories:** Food · Transport · Shopping · Bills · Health · Education · Fun · Other  
**Income Categories:** Salary · Freelance · Business · Investment · Gift · Other

---

## 📱 App Size

| Build | Size |
|---|---|
| Debug APK | ~65 MB |
| Release APK (arm64) | **~17 MB** |
| Play Store download (AAB) | ~8–12 MB |

---

## 🔮 Future Enhancements

- [ ] Dark mode
- [ ] Export to CSV
- [ ] Recurring transactions
- [ ] Cloud backup
- [ ] Home screen widget

---

## 👨‍💻 Built With

[Flutter](https://flutter.dev) · [Riverpod](https://riverpod.dev) · [Hive](https://docs.hivedb.dev) · [fl_chart](https://pub.dev/packages/fl_chart) · [Poppins](https://fonts.google.com/specimen/Poppins)

*Made with 💚 for students and office workers*
