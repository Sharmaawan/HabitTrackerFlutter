# 🎯 Habit Tracker - Flutter Application

A comprehensive habit tracking application built with Flutter, demonstrating industrial best practices including MobX state management, comprehensive testing, and beautiful UI/UX.

## ✨ Features

### Core Functionality
- **Custom Habit Creation**: Create habits with name, description, category, frequency (daily/weekly), priority, and target time
- **Streak Tracking**: Track current and longest streaks with visual indicators
- **Daily Completions**: Mark habits as complete with satisfying animations and confetti effects
- **Progress Visualization**: Beautiful charts showing weekly and monthly completion statistics
- **Achievement System**: Unlock badges and achievements for milestones
- **Motivational Quotes**: Daily inspiration to keep you motivated
### Technical Features
- **MobX State Management**: Reactive state management for habits, statistics, and theme
- **Email/Password Authentication**: Secure authentication with password strength indicator
- **Local Notifications**: Optional daily reminders for each habit
- **Hive Database**: Fast local data persistence
- **Light/Dark Theme**: Adaptive theme support with smooth transitions
- **Comprehensive Testing**: 15+ test cases covering edge cases and widget tests

## 🏗️ Architecture

### Project Structure
```
lib/
├── models/           # Data models (Habit, User, Achievement)
├── services/         # Business logic services (Auth, Notifications)
├── stores/           # MobX stores for state management
├── screens/          # UI screens
├── widgets/          # Reusable UI components
└── utils/            # Utilities (Theme, Quotes)

test/
├── models/           # Model unit tests
└── widgets/          # Widget tests
```

### Key Components

#### Reusable Widgets
- **HabitCard**: Displays habit information with completion status
- **StreakCounter**: Animated streak counter with fire emoji
- **ProgressChart**: Bar charts for weekly/monthly statistics
- **CompletionRateChart**: Circular progress indicator
- **AchievementWidget**: Display locked/unlocked achievements
- **CategoryBadge**: Filterable category badges
- **CustomDialog**: Animated dialog with confirm/cancel actions

#### State Management
- **HabitStore**: Manages all habit operations and computed statistics
- **ThemeStore**: Handles theme switching (light/dark mode)

#### Services
- **AuthService**: User authentication with email/password validation
- **NotificationService**: Local notifications for habit reminders

## 🚀 Getting Started

### Prerequisites
- Flutter SDK (3.8.1 or higher)
- Dart SDK
- Android Studio / VS Code
- Android Emulator or Physical Device

### Installation

1. **Clone the repository**
   ```bash
   cd Habitprototype
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Generate code for MobX and Hive**
   ```bash
   flutter pub run build_runner build --delete-conflicting-outputs
   ```

4. **Run the app**
   ```bash
   flutter run
   ```

### Running Tests

```bash
# Run all tests
flutter test

# Run specific test file
flutter test test/models/habit_test.dart

# Run with coverage
flutter test --coverage
```

## 📱 Screens

### Authentication Screen
- Login and Register tabs
- Email validation
- Password strength indicator with real-time feedback
- Visual requirements checklist

### Home Screen
- Motivational quote of the day
- Quick stats (completed today, current streak, best streak)
- Category filters
- List of all habits with completion status
- Pull-to-refresh
- Confetti animation on completion

### Add Habit Screen
- Habit name and description
- Category selection with color-coded badges
- Frequency selection (daily/weekly)
- Priority selection (low/medium/high)
- Target time picker
- Notification toggle

### Habit Detail Screen
- Comprehensive habit information
- Current and longest streak counters
- Motivational messages based on streak
- Statistics (total completions, 30-day rate, created date)
- Calendar view with marked completion dates
- Edit and delete actions

### Statistics Screen
- Overall completion rate (30 days)
- Summary cards (total habits, completions, streaks)
- Weekly and monthly progress charts
- Habits breakdown by category

### Achievements Screen
- Grid of all achievements
- Progress indicator
- Locked/unlocked states
- Achievement details on tap

## 🎨 Design & Theming

### Color Palette
- **Primary**: #6C63FF (Purple)
- **Secondary**: #00D4AA (Teal)
- **Accent**: #FF6B9D (Pink)
- **Success**: #00D4AA
- **Warning**: #FFA502
- **Error**: #FF6B6B

### Category Colors
Each category has a distinct color for easy identification:
- Health: Teal
- Fitness: Pink
- Productivity: Purple
- Learning: Deep Purple
- Mindfulness: Light Blue
- Social: Light Pink
- Finance: Orange
- Hobbies: Blue

### Animations
- Scale animations on habit completion
- Elastic animations for streak counters
- Fade and scale for dialogs
- Confetti burst on habit completion
- Smooth theme transitions

## 🧪 Testing

### Unit Tests (15+ Test Cases)

#### Streak Calculation Tests
1. Empty completion dates returns 0
2. Single completion today returns 1
3. Consecutive completions calculate correct streak
4. Broken streaks only count recent days
5. Weekly habit streak calculation
6. markAsCompleted updates streaks correctly
7. Duplicate completion doesn't increase streak
8. isCompletedToday returns correct status
9. unmarkCompletion recalculates streak
10. getCompletionRate calculates percentage correctly
11. Longest streak persists after current breaks
12. copyWith creates habit with updated values

#### Edge Cases
13. Future dates don't count in streak
14. Very long streaks (100+ days)
15. Random order completion dates

### Widget Tests
- HabitCard displays correctly
- Interactive elements work
- Completion states render properly
- Callbacks are triggered

## 📦 Dependencies

### Core
- **mobx**: State management
- **flutter_mobx**: Flutter bindings for MobX
- **hive**: Local database
- **hive_flutter**: Flutter integration for Hive

### UI & Visualization
- **fl_chart**: Beautiful charts
- **google_fonts**: Custom fonts
- **lottie**: Animations
- **confetti**: Celebration effects
- **table_calendar**: Calendar widget

### Utilities
- **intl**: Internationalization and formatting
- **timezone**: Timezone support for notifications
- **flutter_local_notifications**: Local notifications
- **crypto**: Password hashing

### Dev Dependencies
- **build_runner**: Code generation
- **mobx_codegen**: MobX code generator
- **hive_generator**: Hive adapters generator
- **mockito**: Testing utilities

## 🏆 Best Practices Implemented

### Code Quality
- ✅ Comprehensive inline comments
- ✅ Clear variable and function names
- ✅ Separation of concerns
- ✅ Reusable components
- ✅ Type-safe code

### Testing
- ✅ 15+ unit tests covering edge cases
- ✅ Widget tests for UI components
- ✅ Test coverage for business logic
- ✅ Edge case handling

### Architecture
- ✅ MobX for reactive state management
- ✅ Service layer for business logic
- ✅ Repository pattern with Hive
- ✅ Clean folder structure

### UI/UX
- ✅ Material Design 3
- ✅ Smooth animations
- ✅ Responsive layouts
- ✅ Light and dark theme support
- ✅ Accessibility considerations

### Performance
- ✅ Lazy loading
- ✅ Efficient state updates
- ✅ Optimized rebuilds with MobX
- ✅ Local data caching

## 🔄 Code Generation

The app uses code generation for MobX stores and Hive adapters. When you modify:
- MobX stores (files ending with `_store.dart`)
- Hive models (files with `@HiveType` annotation)

Run:
```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

Or for continuous watching:
```bash
flutter pub run build_runner watch --delete-conflicting-outputs
```

## 🐛 Known Issues & Future Enhancements

### Future Features
- [ ] Cloud sync with Firebase
- [ ] Social features (share achievements)
- [ ] Habit templates
- [ ] Export data to CSV
- [ ] Widget for home screen
- [ ] Habit groups/categories customization
- [ ] Advanced statistics (trends, predictions)
- [ ] Integration with health apps

### Improvements
- [ ] Edit habit functionality
- [ ] Habit history export
- [ ] More achievement types
- [ ] Custom notification sounds
- [ ] Habit notes/journal

## 📄 License

This project is part of the Flutter Workshop 2025 and is intended for educational purposes.

## 👥 Contributors

Team 6 - Flutter Workshop 2025

## 📧 Support

For issues or questions, please create an issue in the repository.

---

**Built with ❤️ using Flutter**
