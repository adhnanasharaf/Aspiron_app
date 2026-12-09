import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/psc_rules.dart';
import 'quiz_controller.dart';
import 'result_screen.dart';
import 'widgets/anti_cheat_warning_dialog.dart';
import 'widgets/bilingual_question_view.dart';
import 'widgets/question_navigation_sheet.dart';

class QuizScreen extends ConsumerStatefulWidget {
  const QuizScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends ConsumerState<QuizScreen>
    with WidgetsBindingObserver {
  bool _isDialogShowing = false;
  bool _hasNavigatedToResult = false;
  bool _isReady = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    Future.microtask(() async {
      if (!mounted) return;
      await ref.read(quizControllerProvider.notifier).loadMockQuiz();
      if (mounted) {
        setState(() {
          _isReady = true;
        });
      }
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused || state == AppLifecycleState.inactive) {
      final quizState = ref.read(quizControllerProvider);
      if (!quizState.isSubmitted && !_isDialogShowing) {
        ref.read(quizControllerProvider.notifier).handleAppBackgrounded();
        _showWarningDialog();
      }
    }
  }

  void _showWarningDialog() {
    final quizState = ref.read(quizControllerProvider);
    _isDialogShowing = true;
    AntiCheatWarningDialog.show(
      context: context,
      warningCount: quizState.backgroundWarningCount,
      maxWarnings: PscRules.maxBackgroundWarnings,
      onAcknowledge: () {
        _isDialogShowing = false;
        if (quizState.backgroundWarningCount >= PscRules.maxBackgroundWarnings) {
          _navigateToResult();
        }
      },
    );
  }

  void _navigateToResult() {
    if (_hasNavigatedToResult) return;
    _hasNavigatedToResult = true;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (ctx) => const ResultScreen(),
      ),
    );
  }

  String _formatTimer(int totalSeconds) {
    final minutes = (totalSeconds ~/ 60).toString().padLeft(2, '0');
    final seconds = (totalSeconds % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  @override
  Widget build(BuildContext context) {
    final quizState = ref.watch(quizControllerProvider);

    if (!_isReady || quizState.isLoading || quizState.quiz == null) {
      return const Scaffold(
        backgroundColor: AppColors.backgroundDark,
        body: Center(
          child: CircularProgressIndicator(color: AppColors.primaryAccent),
        ),
      );
    }

    // Auto navigate to result if submitted (or already attended)
    if (quizState.isSubmitted && quizState.result != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _navigateToResult();
      });
      return const Scaffold(
        backgroundColor: AppColors.backgroundDark,
        body: Center(
          child: CircularProgressIndicator(color: AppColors.primaryAccent),
        ),
      );
    }

    final quiz = quizState.quiz!;
    if (quiz.questions.isEmpty) {
      return Scaffold(
        backgroundColor: AppColors.backgroundDark,
        appBar: AppBar(
          backgroundColor: AppColors.surfaceDark,
          elevation: 0,
          title: Text(
            quiz.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.inter(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: AppColors.surfaceDark,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.borderDark),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.primaryContainer,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.assignment_outlined,
                      size: 40,
                      color: AppColors.primaryDark,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No Questions Available Yet',
                    style: GoogleFonts.inter(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'No mock test questions have been published for your batch yet. Please check back once your faculty adds questions.',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.inter(
                      fontSize: 13,
                      height: 1.5,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      OutlinedButton.icon(
                        onPressed: () =>
                            ref.read(quizControllerProvider.notifier).loadMockQuiz(),
                        icon: const Icon(Icons.refresh_rounded, size: 16),
                        label: const Text('Refresh'),
                      ),
                      const SizedBox(width: 12),
                      ElevatedButton(
                        onPressed: () => Navigator.of(context).pop(),
                        child: const Text('Go Back'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    final currentQIndex = quizState.currentQuestionIndex;
    final currentQuestion = quiz.questions[currentQIndex];
    final selectedOption = quizState.answers[currentQIndex];
    final isLastQuestion = currentQIndex == quiz.questions.length - 1;
    final isTimerLow = quizState.remainingSeconds <= 120; // 2 minutes left

    return WillPopScope(
      onWillPop: () async {
        final shouldExit = await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            backgroundColor: AppColors.surfaceElevated,
            title: Text(
              'Submit & Exit Mock Exam?',
              style: GoogleFonts.inter(fontWeight: FontWeight.w700, color: AppColors.textPrimary),
            ),
            content: Text(
              'Exiting now will submit your exam with current answers.',
              style: GoogleFonts.inter(color: AppColors.textSecondary),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(false),
                child: const Text('Continue Exam'),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
                onPressed: () => Navigator.of(ctx).pop(true),
                child: const Text('Submit Now'),
              ),
            ],
          ),
        );
        if (shouldExit == true) {
          ref.read(quizControllerProvider.notifier).submitExam();
          _navigateToResult();
        }
        return false;
      },
      child: Scaffold(
        backgroundColor: AppColors.backgroundDark,
        appBar: AppBar(
          backgroundColor: AppColors.surfaceDark,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.grid_view_rounded, color: AppColors.primaryLight),
            tooltip: 'Question Grid',
            onPressed: () {
              QuestionNavigationSheet.show(
                context: context,
                totalQuestions: quiz.totalQuestions,
                currentQuestionIndex: currentQIndex,
                studentAnswers: quizState.answers,
                onSelectQuestion: (index) {
                  ref.read(quizControllerProvider.notifier).goToQuestion(index);
                },
              );
            },
          ),
          title: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Negative Marking Badge
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.errorContainer.withOpacity(0.4),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: AppColors.pscNegativeMark),
                ),
                child: Text(
                  '-0.33 Mark',
                  style: GoogleFonts.robotoMono(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: AppColors.pscNegativeMark,
                  ),
                ),
              ),
            ],
          ),
          actions: [
            // Countdown Timer Badge
            Container(
              margin: const EdgeInsets.only(right: 16),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: isTimerLow
                    ? AppColors.error.withOpacity(0.2)
                    : AppColors.surfaceElevated,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: isTimerLow ? AppColors.error : AppColors.primaryAccent,
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.timer_outlined,
                    size: 16,
                    color: isTimerLow ? AppColors.error : AppColors.primaryAccent,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    _formatTimer(quizState.remainingSeconds),
                    style: GoogleFonts.robotoMono(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: isTimerLow ? AppColors.error : AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        body: Column(
          children: [
            // Exam Progress Line
            LinearProgressIndicator(
              value: (currentQIndex + 1) / quiz.totalQuestions,
              backgroundColor: AppColors.surfaceDark,
              valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primaryLight),
              minHeight: 3.5,
            ),

            // Bilingual Question & Option View
            Expanded(
              child: BilingualQuestionView(
                questionNumber: currentQIndex + 1,
                totalQuestions: quiz.totalQuestions,
                question: currentQuestion,
                selectedOptionIndex: selectedOption,
                isMalayalamPrimary: true,
                onOptionSelected: (idx) {
                  ref.read(quizControllerProvider.notifier).selectOption(idx);
                },
              ),
            ),

            // Bottom Navigation Action Bar
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: const BoxDecoration(
                color: AppColors.surfaceDark,
                border: Border(top: BorderSide(color: AppColors.borderDark)),
              ),
              child: Row(
                children: [
                  // Previous Button
                  OutlinedButton.icon(
                    onPressed: currentQIndex > 0
                        ? () => ref.read(quizControllerProvider.notifier).previousQuestion()
                        : null,
                    icon: const Icon(Icons.arrow_back_ios_rounded, size: 14),
                    label: const Text('Prev'),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      foregroundColor: AppColors.textPrimary,
                      side: const BorderSide(color: AppColors.borderDark),
                    ),
                  ),
                  const Spacer(),

                  // Clear Response
                  if (selectedOption != null)
                    TextButton(
                      onPressed: () =>
                          ref.read(quizControllerProvider.notifier).clearSelection(),
                      child: Text(
                        'Clear',
                        style: GoogleFonts.inter(
                          fontSize: 13,
                          color: AppColors.textMuted,
                        ),
                      ),
                    ),
                  const SizedBox(width: 8),

                  // Next or Submit Button
                  ElevatedButton.icon(
                    onPressed: () {
                      if (isLastQuestion) {
                        ref.read(quizControllerProvider.notifier).submitExam();
                        _navigateToResult();
                      } else {
                        ref.read(quizControllerProvider.notifier).nextQuestion();
                      }
                    },
                    icon: Icon(
                      isLastQuestion ? Icons.check_circle_outline : Icons.arrow_forward_ios_rounded,
                      size: 16,
                    ),
                    label: Text(
                      isLastQuestion ? 'Submit Test' : 'Next Question',
                      style: GoogleFonts.inter(fontWeight: FontWeight.w700),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: isLastQuestion ? AppColors.pscGold : AppColors.primary,
                      foregroundColor: isLastQuestion ? Colors.black : Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
