# Expense Tracker (Local, Offline, Android)

A completely local expense manager for Android. No sign-in, no server, no
internet permission — every expense you add is stored on your phone in a
SQLite database via the `sqflite` package.

## Features
- Add an expense with just a **title** and **amount** (category and date are
  optional extras, default to "Other" / today)
- **Calendar view** — every day shows the total spent that day right on the
  grid; tap a day to see/edit/delete its expenses
- **All Expenses** tab — full history, swipe left to delete, tap to edit
- **Stats** tab — today's total, this month's total, and a spend-by-category
  breakdown
- Amounts formatted in ₹ (INR)

## Tech stack
Flutter (Dart) + `sqflite` for local storage + `table_calendar` for the
calendar UI. Everything runs on-device.

## Project layout
```
app/
  pubspec.yaml        # dependencies
  lib/
    main.dart
    models/expense.dart
    db/database_helper.dart      # all SQLite logic
    utils/currency.dart
    screens/
      home_screen.dart           # bottom nav shell
      calendar_tab.dart
      all_expenses_tab.dart
      stats_tab.dart
      add_edit_expense_screen.dart
.github/workflows/build-apk.yml  # builds the APK automatically on GitHub
```

Note: there's no `android/` folder committed. The GitHub Actions workflow
generates it fresh with `flutter create` on every build (guarantees it
always matches whatever Flutter version is installed on the build server,
so it never goes stale). It then drops the `lib/` code and `pubspec.yaml`
from `app/` into that fresh scaffold before compiling.

## How to get the APK — step by step

1. **Create a new empty repo** on GitHub (github.com → New repository).
   Don't initialize it with a README/gitignore — leave it empty.

2. **Push this project** to it. From inside this folder:
   ```bash
   git init
   git add .
   git commit -m "Initial commit: local expense tracker"
   git branch -M main
   git remote add origin https://github.com/<your-username>/<repo-name>.git
   git push -u origin main
   ```

3. **Watch it build.** Go to your repo's **Actions** tab. A "Build Android
   APK" workflow run starts automatically — it takes about 3–5 minutes.

4. **Download the APK.** Once the run finishes (green check), go to the
   **Releases** section on the right side of your repo's main page → open
   the "Latest build" release → download `app-release.apk` directly to your
   phone's browser.
   (Alternative: the same file is also attached to the workflow run itself,
   under Actions → the run → Artifacts.)

5. **Install it.** Open the downloaded APK on your phone. Android will ask
   you to allow installs from that source (Chrome/Files) the first time —
   allow it, then tap Install.

Every time you push a change to `main`, the workflow re-builds and updates
the "Latest build" release automatically.

## Customizing
- **Categories**: edit the `kCategories` list in
  `app/lib/screens/add_edit_expense_screen.dart`
- **Currency**: edit `app/lib/utils/currency.dart` (change `symbol` and
  `locale`)
- **App color**: change `colorSchemeSeed` in `app/lib/main.dart`
- **App name**: change the `sed` line in `.github/workflows/build-apk.yml`

## Building locally instead (optional)
If you ever install [Flutter](https://docs.flutter.dev/get-started/install)
and Android Studio yourself, you can build without GitHub Actions:
```bash
cd app
flutter create --platforms=android .
flutter pub get
flutter build apk --release
```
The APK will be at `app/build/app/outputs/flutter-apk/app-release.apk`.
