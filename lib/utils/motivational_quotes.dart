import 'dart:math';

/// Collection of motivational quotes for habit tracking
class MotivationalQuotes {
  static final Random _random = Random();

  static const List<String> quotes = [
    "Success is the sum of small efforts repeated day in and day out. - Robert Collier",
    "We are what we repeatedly do. Excellence, then, is not an act, but a habit. - Aristotle",
    "The secret of getting ahead is getting started. - Mark Twain",
    "Your life does not get better by chance, it gets better by change. - Jim Rohn",
    "The only way to do great work is to love what you do. - Steve Jobs",
    "Motivation is what gets you started. Habit is what keeps you going. - Jim Ryun",
    "Quality is not an act, it is a habit. - Aristotle",
    "First forget inspiration. Habit is more dependable. - Octavia Butler",
    "The chains of habit are too weak to be felt until they are too strong to be broken. - Samuel Johnson",
    "Drop by drop is the water pot filled. - Buddha",
    "A journey of a thousand miles begins with a single step. - Lao Tzu",
    "Small daily improvements are the key to staggering long-term results.",
    "Every accomplishment starts with the decision to try.",
    "Discipline is choosing between what you want now and what you want most.",
    "You don't have to be great to start, but you have to start to be great. - Zig Ziglar",
    "The best time to plant a tree was 20 years ago. The second best time is now.",
    "Don't watch the clock; do what it does. Keep going. - Sam Levenson",
    "The only impossible journey is the one you never begin. - Tony Robbins",
    "Believe you can and you're halfway there. - Theodore Roosevelt",
    "It does not matter how slowly you go as long as you do not stop. - Confucius",
    "Success is not final, failure is not fatal: it is the courage to continue that counts. - Winston Churchill",
    "The harder you work for something, the greater you'll feel when you achieve it.",
    "Dream bigger. Do bigger.",
    "Don't stop when you're tired. Stop when you're done.",
    "Great things never come from comfort zones.",
    "Wake up with determination. Go to bed with satisfaction.",
    "Your limitation—it's only your imagination.",
    "Sometimes later becomes never. Do it now.",
    "One day or day one. You decide.",
    "Make each day your masterpiece. - John Wooden",
  ];

  /// Get a random motivational quote
  static String getRandomQuote() {
    return quotes[_random.nextInt(quotes.length)];
  }

  /// Get quote of the day (same quote for entire day)
  static String getQuoteOfTheDay() {
    final now = DateTime.now();
    final dayOfYear = now.difference(DateTime(now.year, 1, 1)).inDays;
    return quotes[dayOfYear % quotes.length];
  }

  /// Get streak-specific motivational message
  static String getStreakMessage(int streak) {
    if (streak == 0) {
      return "Today is a great day to start a new streak! 🌟";
    } else if (streak == 1) {
      return "Great start! Keep it going! 💪";
    } else if (streak < 7) {
      return "You're building momentum! $streak days strong! 🔥";
    } else if (streak < 30) {
      return "Amazing! $streak days streak! You're on fire! 🔥🔥";
    } else if (streak < 100) {
      return "Incredible! $streak days! You're a habit master! 🏆";
    } else {
      return "Legendary! $streak days! You're unstoppable! 👑";
    }
  }

  /// Get completion rate message
  static String getCompletionRateMessage(double rate) {
    if (rate >= 0.9) {
      return "Outstanding! You're crushing it! 🎯";
    } else if (rate >= 0.75) {
      return "Great work! Keep up the excellent progress! ⭐";
    } else if (rate >= 0.5) {
      return "Good job! You're making steady progress! 💪";
    } else if (rate >= 0.25) {
      return "Keep going! Every step counts! 🌱";
    } else {
      return "Remember, progress is progress! Stay consistent! 🎯";
    }
  }

  /// Get encouragement message for missed days
  static String getEncouragementMessage() {
    final messages = [
      "Don't worry about yesterday. Focus on today! 🌟",
      "Every day is a fresh start! You've got this! 💪",
      "Progress, not perfection! Keep moving forward! 🚀",
      "One step at a time. You're doing great! 🌱",
      "Consistency is key! Get back on track today! 🔑",
    ];
    return messages[_random.nextInt(messages.length)];
  }

  /// Get achievement unlocked message
  static String getAchievementMessage(String achievementTitle) {
    final messages = [
      "Amazing! You unlocked: $achievementTitle! 🎉",
      "Congratulations! Achievement unlocked: $achievementTitle! 🏆",
      "Wow! You earned: $achievementTitle! ⭐",
      "Fantastic! New achievement: $achievementTitle! 🎯",
    ];
    return messages[_random.nextInt(messages.length)];
  }
}
