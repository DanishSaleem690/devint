class AppConstants {
  AppConstants._();

  static const String appName = 'DevInterview AI';

  /// Set via --dart-define=GEMINI_API_KEY=your_key or replace here for dev.
  static const String geminiApiKey = String.fromEnvironment(
    'GEMINI_API_KEY',
    defaultValue: 'YOUR_GEMINI_API_KEY',
  );

  static const String geminiModel = 'gemini-2.5-flash';

  static const int questionsPerSession = 10;

  static const List<String> questionCategories = [
    'Angular',
    'React',
    'Flutter',
    'Oracle SQL',
    'JavaScript',
    'TypeScript',
    'System Design',
    'General',
  ];

  static const List<String> difficultyLevels = ['Easy', 'Medium', 'Hard'];
}
