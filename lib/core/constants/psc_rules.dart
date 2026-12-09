/// Kerala PSC Health Inspector Examination Rules & Scoring Constants
class PscRules {
  PscRules._();

  // Kerala PSC Health Inspector Marking Scheme
  static const double correctMark = 1.0;
  static const double negativeMark = 0.33; // Standard 1/3 negative marking
  static const int totalQuestionsDefault = 20; // Default mock quiz batch
  static const int timePerQuestionSeconds = 60; // 1 min per question

  // Anti-Cheat & Proctoring Rules
  static const int maxBackgroundWarnings = 2; // Auto-submit after 2 warnings
  static const int warningDisplayDurationSeconds = 4;

  // Post & Syllabus Metadata
  static const String postTitleEnglish =
      'Health Inspector Gr.II / Junior Health Inspector Gr.II';
  static const String postTitleMalayalam =
      'ഹെൽത്ത് ഇൻസ്പെക്ടർ ഗ്രേഡ് II / ജൂനിയർ ഹെൽത്ത് ഇൻസ്പെക്ടർ';
  static const String department = 'Health Services / Municipal Common Service';
  static const String stateExamBody = 'Kerala Public Service Commission (KPSC)';

  // Calculate Kerala PSC Final Score
  static double calculatePscScore({
    required int correctAnswers,
    required int incorrectAnswers,
  }) {
    final double raw = (correctAnswers * correctMark) - (incorrectAnswers * negativeMark);
    return raw < 0 ? 0.0 : double.parse(raw.toStringAsFixed(2));
  }
}
