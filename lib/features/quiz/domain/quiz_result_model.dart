import 'question_model.dart';

/// Represents the final computed score & evaluation breakdown
class QuizResultModel {
  final String quizId;
  final String quizTitle;
  final int totalQuestions;
  final int correctCount;
  final int incorrectCount;
  final int skippedCount;
  final double scoreEarned;
  final double totalMarks;
  final double accuracyPercentage;
  final int timeTakenSeconds;
  final String estimatedRankTier;
  final Map<int, int?> studentAnswers; // QuestionIndex -> SelectedOptionIndex (null if skipped)
  final List<QuestionModel> questions;

  const QuizResultModel({
    required this.quizId,
    required this.quizTitle,
    required this.totalQuestions,
    required this.correctCount,
    required this.incorrectCount,
    required this.skippedCount,
    required this.scoreEarned,
    required this.totalMarks,
    required this.accuracyPercentage,
    required this.timeTakenSeconds,
    required this.estimatedRankTier,
    required this.studentAnswers,
    required this.questions,
  });
}
