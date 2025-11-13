# 🚀 Quick Setup Guide

Follow these steps to get the Habit Tracker app running on your machine.

## Prerequisites Check

Before starting, ensure you have:
- [ ] Flutter SDK installed (run `flutter --version`)
- [ ] Dart SDK installed (comes with Flutter)
- [ ] Android Studio or VS Code with Flutter extension
- [ ] Android Emulator or Physical Device connected

## Step-by-Step Setup

### 1. Install Dependencies

Open terminal in the project directory and run:

```bash
flutter pub get
```

This will download all the required packages listed in `pubspec.yaml`.

### 2. Generate Required Code

The app uses code generation for MobX stores and Hive adapters. Run:

```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

**What this does:**
- Generates `*.g.dart` files for Hive models (habit.g.dart, user.g.dart)
- Generates MobX store files (habit_store.g.dart, theme_store.g.dart)

**Expected output files:**
- `lib/models/habit.g.dart`
- `lib/models/user.g.dart`
- `lib/stores/habit_store.g.dart`
- `lib/stores/theme_store.g.dart`

If you see any errors, make sure all dependencies are installed correctly.

### 3. Verify Setup

Check if everything is ready:

```bash
flutter doctor
```

All checkmarks should be green. If not, follow the instructions provided by flutter doctor.

### 4. Run the App

#### On Android Emulator:
```bash
flutter run
```

#### On Specific Device:
```bash
# List all devices
flutter devices

# Run on specific device
flutter run -d <device_id>
```

#### On Chrome (Web):
```bash
flutter run -d chrome
```

### 5. Run Tests

Verify everything works by running tests:

```bash
# Run all tests
flutter test

# Run specific test file
flutter test test/models/habit_test.dart

# Run with coverage
flutter test --coverage
```

## Common Issues & Solutions

### Issue 1: Code generation fails

**Error:** `The part '<file>.g.dart' was not found`

**Solution:**
```bash
flutter clean
flutter pub get
flutter pub run build_runner build --delete-conflicting-outputs
```

### Issue 2: Dependencies conflict

**Error:** `version solving failed`

**Solution:**
```bash
flutter pub upgrade
flutter pub get
```

### Issue 3: Gradle build fails

**Error:** `Gradle task bundleRelease failed`

**Solution:**
1. Update Android SDK in Android Studio
2. Ensure Java JDK is installed
3. Clean and rebuild:
```bash
cd android
./gradlew clean
cd ..
flutter clean
flutter run
```

### Issue 4: App crashes on startup

**Error:** App crashes or shows white screen

**Solution:**
1. Check if code generation completed successfully
2. Ensure all adapters are registered in main.dart
3. Clear app data and restart:
```bash
flutter clean
flutter run
```

## Development Workflow

### Making Changes

1. **Modify models or stores**
   - After changing `@HiveType` models or MobX stores
   - Run: `flutter pub run build_runner build --delete-conflicting-outputs`

2. **Hot reload**
   - Press `r` in terminal
   - Or save file in your IDE with hot reload enabled

3. **Hot restart**
   - Press `R` in terminal
   - Needed when modifying main(), adding assets, etc.

### Continuous Code Generation

For active development, run build_runner in watch mode:

```bash
flutter pub run build_runner watch --delete-conflicting-outputs
```

This automatically regenerates code when files change.

## Building for Release

### Android APK

```bash
flutter build apk --release
```

Output: `build/app/outputs/flutter-apk/app-release.apk`

### Android App Bundle (for Play Store)

```bash
flutter build appbundle --release
```

Output: `build/app/outputs/bundle/release/app-release.aab`

### iOS (requires macOS)

```bash
flutter build ios --release
```

## Testing Checklist

Before considering setup complete, test:

- [ ] App launches successfully
- [ ] Can register a new user
- [ ] Can login with created user
- [ ] Can create a new habit
- [ ] Can mark habit as complete (see confetti animation)
- [ ] Can view statistics screen
- [ ] Can view achievements screen
- [ ] Theme toggle works (light/dark)
- [ ] All tests pass (`flutter test`)

## Next Steps

1. Read the main README.md for detailed documentation
2. Explore the codebase structure
3. Try creating your first habit!
4. Check out the test files to understand testing patterns

## Need Help?

- Check the main README.md
- Review Flutter documentation: https://flutter.dev/docs
- Review MobX documentation: https://mobx.netlify.app/
- Check GitHub issues for similar problems

## Quick Commands Reference

```bash
# Setup
flutter pub get
flutter pub run build_runner build --delete-conflicting-outputs

# Run
flutter run

# Test
flutter test

# Clean
flutter clean

# Build
flutter build apk --release

# Code generation (watch mode)
flutter pub run build_runner watch
```

---

**Happy Coding! 🎉**
