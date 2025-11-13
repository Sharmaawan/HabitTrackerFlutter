# 🎯 Next Steps - Getting Your Habit Tracker Running

## ⚡ Quick Start (5 Minutes)

### Step 1: Open Terminal in Project Directory
Make sure you're in the `Habitprototype` folder.

### Step 2: Install Dependencies
```bash
flutter pub get
```
⏱️ Takes ~30 seconds

### Step 3: Generate Required Code (IMPORTANT!)
```bash
flutter pub run build_runner build --delete-conflicting-outputs
```
⏱️ Takes ~1-2 minutes

**What this does:**
- Creates `habit.g.dart` and `user.g.dart` (Hive adapters)
- Creates `habit_store.g.dart` and `theme_store.g.dart` (MobX stores)

### Step 4: Run the App
```bash
flutter run
```
⏱️ First run takes ~2-3 minutes

---

## 📱 First Time Using the App

### Create Your Account
1. App opens to Authentication screen
2. Tap "Register" tab
3. Enter your name, email, and password
4. Watch the password strength indicator
5. Make sure password meets all requirements (green checkmarks)
6. Tap "Register"

### Create Your First Habit
1. Tap the "Add Habit" button (floating action button)
2. Enter habit name (e.g., "Morning Exercise")
3. Optional: Add description
4. Select a category (e.g., "Fitness")
5. Choose frequency (Daily recommended for first habit)
6. Select priority
7. Set target time
8. Enable notifications if desired
9. Tap "Create Habit"

### Complete Your First Habit
1. Find your habit on home screen
2. Tap the checkbox on the right
3. Watch the confetti animation! 🎉
4. Check your streak counter

---

## 🧪 Verify Everything Works

### Run Tests
```bash
flutter test
```

✅ You should see: **All tests passed!**

If tests fail, ensure code generation completed successfully.

---

## 🎨 Explore Features

### 1. Try Light/Dark Theme
- Tap the theme icon (sun/moon) in the top-right of home screen
- Watch smooth theme transition

### 2. View Statistics
- Tap the bar chart icon
- See your weekly and monthly progress
- Check completion rates

### 3. Check Achievements
- Tap the trophy icon
- View locked and unlocked achievements
- Tap any achievement for details

### 4. View Habit Details
- Tap any habit card
- See detailed statistics
- View calendar with marked completion dates
- Check streak counters

### 5. Filter by Category
- Scroll the category badges horizontally
- Tap a category to filter
- Tap "All" to remove filter

---

## 📊 Understanding the App

### Home Screen Elements

**Quote Card** (Top)
- Daily motivational quote changes each day

**Stats Cards**
- Today: Habits completed today / Total habits
- Streak: Your current highest streak
- Best: Your all-time longest streak

**Category Filters**
- Horizontal scrollable list
- Tap to filter habits
- Color-coded for visual clarity

**Habit Cards**
- Show all habit information
- Tap card → View details
- Tap checkbox → Complete/Uncomplete

### Creating Good Habits

**Tips for Success:**
1. Start with 2-3 habits (don't overwhelm yourself)
2. Use daily frequency for consistency
3. Set realistic target times
4. Enable notifications for reminders
5. Track for at least 21 days to form habit

**Suggested First Habits:**
- Morning Exercise (Fitness, 7:00 AM)
- Drink Water (Health, 8:00 AM)
- Read 10 Pages (Learning, 9:00 PM)

---

## 🔥 Building Streaks

### How Streaks Work

**Daily Habits:**
- Complete today → Streak +1
- Miss a day → Streak resets to 0
- Yesterday's completion counts toward streak

**Weekly Habits:**
- Complete within 7 days → Streak +1
- Miss a week → Streak resets

### Streak Tips
1. Complete habits early in the day
2. Check app daily
3. Don't break the chain!
4. Longest streak is permanent (your record)

---

## 🏆 Unlocking Achievements

### Available Achievements

**Getting Started**
- First Habit: Create your first habit
- First Step: Complete a habit once

**Streak Achievements**
- Week Warrior: 7-day streak 🔥
- Month Master: 30-day streak 💪
- Century Champion: 100-day streak 🏆

**Completion Achievements**
- Centurion: 100 completions 💯
- Elite Performer: 500 completions ⭐
- Legend: 1000 completions 👑

**Other**
- Habit Collector: Create 10 habits 📚
- Perfect Week: Complete all habits for 7 days 🎯
- Perfect Month: Complete all habits for 30 days 🌟

---

## 🐛 Troubleshooting

### App won't start?
```bash
flutter clean
flutter pub get
flutter pub run build_runner build --delete-conflicting-outputs
flutter run
```

### Code generation errors?
Ensure you're in the correct directory and have internet connection.

### Tests failing?
Check if all `.g.dart` files were generated in `lib/models/` and `lib/stores/`.

### Hot reload not working?
- After changing models or stores, stop the app and run code generation again
- Press `R` for hot restart instead of `r` for hot reload

---

## 📚 Learn More

### Key Files to Understand

**For Beginners:**
1. `lib/main.dart` - App entry point
2. `lib/models/habit.dart` - Understand Habit model
3. `lib/screens/home_screen.dart` - Main screen logic

**For Intermediate:**
4. `lib/stores/habit_store.dart` - MobX state management
5. `lib/services/auth_service.dart` - Authentication logic
6. `test/models/habit_test.dart` - Testing examples

**For Advanced:**
7. Complete codebase exploration
8. Modify and extend features

### Recommended Learning Path
1. ✅ Run the app (you're here!)
2. 📖 Read `README.md` for full documentation
3. 🧪 Check test files to understand testing
4. 🎨 Explore widgets to see reusable components
5. 🔧 Try modifying a feature
6. 🚀 Add your own feature!

---

## 🎯 Challenge Yourself

### Week 1 Goals
- [ ] Create 3 habits
- [ ] Complete all habits for 3 consecutive days
- [ ] Unlock "Week Warrior" achievement
- [ ] Try both light and dark themes
- [ ] View your statistics

### Week 2 Goals
- [ ] Reach 7-day streak on at least one habit
- [ ] Create 5 different categories of habits
- [ ] Complete 50 total habit checks
- [ ] Explore all screens
- [ ] Share your progress!

---

## 💡 Pro Tips

1. **Morning Routine**: Create 3-4 morning habits and complete them together
2. **Evening Reflection**: Check app before bed to see your progress
3. **Category Strategy**: Use colors to quickly identify habit types
4. **Notification Timing**: Set reminders 15 minutes before actual habit time
5. **Realistic Goals**: Start small and build up
6. **Consistency > Perfection**: Better to do 5 minutes daily than 1 hour occasionally

---

## 🚀 What's Next?

### Immediate Actions
1. ✅ Generate code (`flutter pub run build_runner build --delete-conflicting-outputs`)
2. ✅ Run the app (`flutter run`)
3. ✅ Create account
4. ✅ Add first habit
5. ✅ Complete it!

### This Week
- Use the app daily
- Build a 7-day streak
- Unlock first achievements
- Explore all features

### This Month
- Maintain consistent habits
- Track your progress
- See the transformation!

---

## 🎉 You're Ready!

Everything is set up and ready to go. Your journey to better habits starts now!

**Remember:** 
- The app is just a tool
- Real change comes from your commitment
- Small, consistent actions lead to big results
- Celebrate every streak, no matter how small

**Ready to start?** Run the commands above and create your first habit! 💪

---

**Questions?** Check `README.md` or `SETUP.md` for detailed information.

**Good luck building better habits! 🌟**
