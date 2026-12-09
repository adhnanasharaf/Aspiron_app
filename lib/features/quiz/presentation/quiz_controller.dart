import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/psc_rules.dart';
import '../../auth/presentation/auth_controller.dart';
import '../data/quiz_repository.dart';
import '../domain/question_model.dart';
import '../domain/quiz_model.dart';
import '../domain/quiz_result_model.dart';

final quizRepositoryProvider = Provider<QuizRepository>((ref) {
  return QuizRepository();
});

class QuizState {
  final bool isLoading;
  final QuizModel? quiz;
  final int currentQuestionIndex;
  final Map<int, int?> answers; // QuestionIndex -> OptionIndex
  final int remainingSeconds;
  final int totalSeconds;
  final int backgroundWarningCount;
  final bool isSubmitted;
  final QuizResultModel? result;
  final String? errorMessage;

  const QuizState({
    this.isLoading = true,
    this.quiz,
    this.currentQuestionIndex = 0,
    this.answers = const {},
    this.remainingSeconds = 900,
    this.totalSeconds = 900,
    this.backgroundWarningCount = 0,
    this.isSubmitted = false,
    this.result,
    this.errorMessage,
  });

  QuizState copyWith({
    bool? isLoading,
    QuizModel? quiz,
    int? currentQuestionIndex,
    Map<int, int?>? answers,
    int? remainingSeconds,
    int? totalSeconds,
    int? backgroundWarningCount,
    bool? isSubmitted,
    QuizResultModel? result,
    String? errorMessage,
  }) {
    return QuizState(
      isLoading: isLoading ?? this.isLoading,
      quiz: quiz ?? this.quiz,
      currentQuestionIndex: currentQuestionIndex ?? this.currentQuestionIndex,
      answers: answers ?? this.answers,
      remainingSeconds: remainingSeconds ?? this.remainingSeconds,
      totalSeconds: totalSeconds ?? this.totalSeconds,
      backgroundWarningCount:
          backgroundWarningCount ?? this.backgroundWarningCount,
      isSubmitted: isSubmitted ?? this.isSubmitted,
      result: result ?? this.result,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}

class QuizController extends StateNotifier<QuizState> {
  final QuizRepository _repository;
  final String? _studentId;
  final String? _batchId;
  Timer? _countdownTimer;

  QuizController({
    required QuizRepository repository,
    String? studentId,
    String? batchId,
  })  : _repository = repository,
        _studentId = studentId,
        _batchId = batchId,
        super(const QuizState()) {
    loadMockQuiz();
  }

  Future<void> loadMockQuiz() async {
    state = const QuizState(isLoading: true);
    try {
      final quiz = await _repository.getHealthInspectorMockQuiz(batchId: _batchId);

      // Check if student already attended this published test
      if (_studentId != null && _studentId!.isNotEmpty) {
        final existing = await _repository.getExistingAttempt(
          studentId: _studentId!,
          quizId: quiz.id,
        );
        if (existing != null) {
          final int correct = (existing['correct_count'] as num?)?.toInt() ?? 0;
          final int incorrect = (existing['incorrect_count'] as num?)?.toInt() ?? 0;
          final int skipped = (existing['skipped_count'] as num?)?.toInt() ?? 0;
          final int totalQ = quiz.totalQuestions > 0
              ? quiz.totalQuestions
              : (correct + incorrect + skipped);
          final double rawScore = (existing['score'] as num?)?.toDouble() ?? 0.0;
          final double totalMarks = totalQ * quiz.marksPerQuestion;
          final double accuracy = (correct + incorrect) > 0
              ? (correct / (correct + incorrect)) * 100
              : 0.0;

          final existingResult = QuizResultModel(
            quizId: quiz.id,
            quizTitle: quiz.title,
            totalQuestions: totalQ,
            correctCount: correct,
            incorrectCount: incorrect,
            skippedCount: skipped,
            scoreEarned: rawScore,
            totalMarks: totalMarks,
            accuracyPercentage: double.parse(accuracy.toStringAsFixed(1)),
            timeTakenSeconds: (existing['time_taken_seconds'] as num?)?.toInt() ?? 0,
            estimatedRankTier: _calculateRankTier(rawScore, totalMarks),
            studentAnswers: const {},
            questions: quiz.questions,
          );

          state = QuizState(
            isLoading: false,
            quiz: quiz,
            isSubmitted: true,
            result: existingResult,
          );
          return;
        }
      }

      final totalSec = quiz.durationMinutes * 60;

      state = QuizState(
        isLoading: false,
        quiz: quiz,
        currentQuestionIndex: 0,
        answers: {},
        remainingSeconds: totalSec,
        totalSeconds: totalSec,
        backgroundWarningCount: 0,
        isSubmitted: false,
      );

      if (quiz.questions.isNotEmpty) {
        _startTimer();
      }
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
    }
  }

  void _startTimer() {
    _countdownTimer?.cancel();
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (state.remainingSeconds <= 1) {
        timer.cancel();
        submitExam();
      } else {
        state = state.copyWith(remainingSeconds: state.remainingSeconds - 1);
      }
    });
  }

  void selectOption(int optionIndex) {
    if (state.isSubmitted) return;
    final updatedAnswers = Map<int, int?>.from(state.answers);
    updatedAnswers[state.currentQuestionIndex] = optionIndex;
    state = state.copyWith(answers: updatedAnswers);
  }

  void clearSelection() {
    if (state.isSubmitted) return;
    final updatedAnswers = Map<int, int?>.from(state.answers);
    updatedAnswers.remove(state.currentQuestionIndex);
    state = state.copyWith(answers: updatedAnswers);
  }

  void goToQuestion(int index) {
    if (state.quiz == null) return;
    if (index >= 0 && index < state.quiz!.questions.length) {
      state = state.copyWith(currentQuestionIndex: index);
    }
  }

  void nextQuestion() {
    if (state.quiz == null) return;
    if (state.currentQuestionIndex < state.quiz!.questions.length - 1) {
      state = state.copyWith(currentQuestionIndex: state.currentQuestionIndex + 1);
    }
  }

  void previousQuestion() {
    if (state.currentQuestionIndex > 0) {
      state = state.copyWith(currentQuestionIndex: state.currentQuestionIndex - 1);
    }
  }

  /// Called when student backgrounds or switches apps
  void handleAppBackgrounded() {
    if (state.isSubmitted) return;

    final newCount = state.backgroundWarningCount + 1;
    state = state.copyWith(backgroundWarningCount: newCount);

    debugPrint('[QuizAntiCheat] Background violation #$newCount detected');
    if (newCount >= PscRules.maxBackgroundWarnings) {
      submitExam();
    }
  }

  /// Submit exam and calculate Kerala PSC score breakdown
  void submitExam() {
    if (state.isSubmitted || state.quiz == null) return;
    _countdownTimer?.cancel();

    final quiz = state.quiz!;
    int correct = 0;
    int incorrect = 0;
    int skipped = 0;

    for (int i = 0; i < quiz.questions.length; i++) {
      final selectedOpt = state.answers[i];
      if (selectedOpt == null) {
        skipped++;
      } else if (selectedOpt == quiz.questions[i].correctOptionIndex) {
        correct++;
      } else {
        incorrect++;
      }
    }

    // Kerala PSC Scoring Formula: Score = (Correct * 1.0) - (Incorrect * 0.33)
    final double rawScore = PscRules.calculatePscScore(
      correctAnswers: correct,
      incorrectAnswers: incorrect,
    );

    final double totalMarks = quiz.totalPossibleMarks;
    final double accuracy = (correct + incorrect) > 0
        ? (correct / (correct + incorrect)) * 100
        : 0.0;

    final String rankTier = _calculateRankTier(rawScore, totalMarks);

    final result = QuizResultModel(
      quizId: quiz.id,
      quizTitle: quiz.title,
      totalQuestions: quiz.totalQuestions,
      correctCount: correct,
      incorrectCount: incorrect,
      skippedCount: skipped,
      scoreEarned: rawScore,
      totalMarks: totalMarks,
      accuracyPercentage: double.parse(accuracy.toStringAsFixed(1)),
      timeTakenSeconds: state.totalSeconds - state.remainingSeconds,
      estimatedRankTier: rankTier,
      studentAnswers: state.answers,
      questions: quiz.questions,
    );

    state = state.copyWith(
      isSubmitted: true,
      result: result,
    );

    if (_studentId != null && _studentId!.isNotEmpty) {
      _repository.submitQuizAttempt(
        studentId: _studentId!,
        quizId: quiz.id,
        score: rawScore,
        correctCount: correct,
        incorrectCount: incorrect,
        skippedCount: skipped,
        timeTakenSeconds: result.timeTakenSeconds,
        cheatingViolationsCount: state.backgroundWarningCount,
      );
    }
  }

  String _calculateRankTier(double rawScore, double totalMarks) {
    if (totalMarks <= 0) return 'Completed';
    if (rawScore >= totalMarks * 0.75) {
      return 'Rank 1 - 50 (Distinction)';
    } else if (rawScore >= totalMarks * 0.50) {
      return 'Rank 51 - 200 (Main List)';
    } else if (rawScore >= totalMarks * 0.35) {
      return 'Supplementary List';
    } else {
      return 'Needs More Revision';
    }
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    super.dispose();
  }
}

final quizControllerProvider =
    StateNotifierProvider<QuizController, QuizState>((ref) {
  final repository = ref.watch(quizRepositoryProvider);
  final user = ref.watch(authControllerProvider).session?.user;
  return QuizController(
    repository: repository,
    studentId: user?.id,
    batchId: user?.enrolledBatchId,
  );
});
