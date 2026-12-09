import 'question_model.dart';
export 'quiz_result_model.dart';

/// Represents a Kerala PSC Mock Exam / Quiz Session
class QuizModel {
  final String id;
  final String title;
  final String titleMalayalam;
  final String category;
  final int durationMinutes;
  final double marksPerQuestion;
  final double negativeMarksPerQuestion;
  final List<QuestionModel> questions;

  const QuizModel({
    required this.id,
    required this.title,
    required this.titleMalayalam,
    required this.category,
    required this.durationMinutes,
    this.marksPerQuestion = 1.0,
    this.negativeMarksPerQuestion = 0.33,
    required this.questions,
  });

  int get totalQuestions => questions.length;
  double get totalPossibleMarks => questions.length * marksPerQuestion;
}
