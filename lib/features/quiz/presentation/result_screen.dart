import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:percent_indicator/circular_percent_indicator.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/theme/malayalam_typography.dart';
import '../domain/question_model.dart';
import '../domain/quiz_result_model.dart';
import 'quiz_controller.dart';

class ResultScreen extends ConsumerWidget {
  const ResultScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final quizState = ref.watch(quizControllerProvider);
    final result = quizState.result;

    if (result == null) {
      return Scaffold(
        backgroundColor: AppColors.backgroundDark,
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text('No exam results found.', style: TextStyle(color: AppColors.textPrimary)),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => Navigator.of(context).pushReplacementNamed('/dashboard'),
                child: const Text('Back to Dashboard'),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.backgroundDark,
      appBar: AppBar(
        backgroundColor: AppColors.surfaceDark,
        elevation: 0,
        title: Text(
          'PSC Exam Performance Report',
          style: GoogleFonts.inter(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.close, color: AppColors.textSecondary),
            onPressed: () => Navigator.of(context).pushReplacementNamed('/dashboard'),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 18.0, vertical: 16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Score Summary Card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF131B2E), Color(0xFF1E2942)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: AppColors.borderDark),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.3),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Column(
                children: [
                  // Rank Tier Badge
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppColors.pscGold.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppColors.pscGold),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.emoji_events_rounded, color: AppColors.pscGold, size: 16),
                        const SizedBox(width: 6),
                        Text(
                          result.estimatedRankTier,
                          style: GoogleFonts.inter(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: AppColors.pscGold,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Circular Accuracy Indicator
                  CircularPercentIndicator(
                    radius: 54.0,
                    lineWidth: 9.0,
                    percent: (result.scoreEarned / result.totalMarks).clamp(0.0, 1.0),
                    center: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          '${result.scoreEarned}',
                          style: GoogleFonts.robotoMono(
                            fontWeight: FontWeight.w800,
                            fontSize: 24.0,
                            color: AppColors.primaryAccent,
                          ),
                        ),
                        Text(
                          '/ ${result.totalMarks.toInt()} Marks',
                          style: GoogleFonts.inter(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textMuted,
                          ),
                        ),
                      ],
                    ),
                    progressColor: AppColors.primaryLight,
                    backgroundColor: AppColors.surfaceDark,
                    circularStrokeCap: CircularStrokeCap.round,
                    animation: true,
                    animationDuration: 1000,
                  ),
                  const SizedBox(height: 20),

                  // 3-Column Breakdown (Correct, Incorrect, Skipped)
                  Row(
                    children: [
                      _buildScoreStatBox(
                        label: 'Correct (+1.0)',
                        count: '${result.correctCount}',
                        color: AppColors.success,
                        bgColor: AppColors.successContainer.withOpacity(0.3),
                      ),
                      const SizedBox(width: 10),
                      _buildScoreStatBox(
                        label: 'Wrong (-0.33)',
                        count: '${result.incorrectCount}',
                        color: AppColors.error,
                        bgColor: AppColors.errorContainer.withOpacity(0.3),
                      ),
                      const SizedBox(width: 10),
                      _buildScoreStatBox(
                        label: 'Skipped (0)',
                        count: '${result.skippedCount}',
                        color: AppColors.textMuted,
                        bgColor: AppColors.surfaceDark,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Review List (only when per-question answers are available in this session)
            if (result.studentAnswers.isNotEmpty) ...[
              // Question Review Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Detailed Answer Review & Solutions',
                    style: GoogleFonts.inter(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  Text(
                    '${result.questions.length} Items',
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              ...List.generate(result.questions.length, (idx) {
                final q = result.questions[idx];
                final userChoice = result.studentAnswers[idx];
                final isCorrect = userChoice == q.correctOptionIndex;
                final isSkipped = userChoice == null;

                return _buildReviewCard(
                  questionIndex: idx + 1,
                  question: q,
                  userChoice: userChoice,
                  isCorrect: isCorrect,
                  isSkipped: isSkipped,
                );
              }),
            ] else ...[
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.surfaceDark,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.borderDark),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.check_circle_outline_rounded, color: AppColors.success, size: 22),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'You have already completed this mock test. Your score has been recorded. Wait for the next test to be published for your batch.',
                        style: GoogleFonts.inter(
                          fontSize: 12.5,
                          height: 1.45,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 24),

            // Back to Dashboard Button (No Retake Allowed)
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () => Navigator.of(context).pushReplacementNamed('/dashboard'),
                icon: const Icon(Icons.dashboard_rounded),
                label: const Text('Back to Batch Dashboard'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildScoreStatBox({
    required String label,
    required String count,
    required Color color,
    required Color bgColor,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withOpacity(0.4)),
        ),
        child: Column(
          children: [
            Text(
              count,
              style: GoogleFonts.robotoMono(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: color,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: GoogleFonts.inter(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildReviewCard({
    required int questionIndex,
    required QuestionModel question,
    required int? userChoice,
    required bool isCorrect,
    required bool isSkipped,
  }) {
    Color badgeColor = isCorrect
        ? AppColors.success
        : isSkipped
            ? AppColors.textMuted
            : AppColors.error;

    String statusText = isCorrect
        ? 'Correct (+1.0)'
        : isSkipped
            ? 'Skipped (0.0)'
            : 'Incorrect (-0.33)';

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceDark,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: badgeColor.withOpacity(0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Status
          Row(
            children: [
              Expanded(
                child: Text(
                  'Q$questionIndex • ${question.topicTag}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.robotoMono(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primaryAccent,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: badgeColor.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  statusText,
                  style: GoogleFonts.inter(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: badgeColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Malayalam Question Text
          Text(
            question.questionMalayalam,
            style: MalayalamTypography.malayalamTitle(
              fontSize: 14,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          // English Question
          Text(
            question.questionEnglish,
            style: GoogleFonts.inter(
              fontSize: 12,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 12),
          const Divider(color: AppColors.borderDark),
          const SizedBox(height: 8),

          // Options Breakdown
          for (int i = 0; i < question.optionsMalayalam.length; i++) ...[
            _buildReviewOptionRow(
              index: i,
              textEn: question.optionsEnglish[i],
              textMl: question.optionsMalayalam[i],
              isCorrectOption: i == question.correctOptionIndex,
              isUserChoice: i == userChoice,
            ),
            const SizedBox(height: 6),
          ],

          const SizedBox(height: 12),
          // Malayalam Pedagogical Explanation Box
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.surfaceElevated,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.primaryDark.withOpacity(0.4)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.lightbulb_outline_rounded, size: 16, color: AppColors.pscGold),
                    const SizedBox(width: 6),
                    Text(
                      'വിശദീകരണം (Explanation):',
                      style: MalayalamTypography.malayalamTitle(
                        fontSize: 13,
                        color: AppColors.pscGold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  question.explanationMalayalam,
                  style: MalayalamTypography.malayalamBody(
                    fontSize: 13,
                    color: AppColors.textPrimary,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReviewOptionRow({
    required int index,
    required String textEn,
    required String textMl,
    required bool isCorrectOption,
    required bool isUserChoice,
  }) {
    String letter = String.fromCharCode(65 + index);
    Color rowColor = AppColors.surfaceElevated;
    Color borderColor = AppColors.borderDark;
    Color textColor = AppColors.textSecondary;

    if (isCorrectOption) {
      rowColor = AppColors.successContainer.withOpacity(0.3);
      borderColor = AppColors.success;
      textColor = AppColors.success;
    } else if (isUserChoice) {
      rowColor = AppColors.errorContainer.withOpacity(0.3);
      borderColor = AppColors.error;
      textColor = AppColors.error;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: rowColor,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: borderColor),
      ),
      child: Row(
        children: [
          Text(
            '$letter.',
            style: GoogleFonts.robotoMono(
              fontWeight: FontWeight.w700,
              color: textColor,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              '$textMl ($textEn)',
              style: GoogleFonts.inter(
                fontSize: 12,
                fontWeight: isCorrectOption || isUserChoice ? FontWeight.w600 : FontWeight.w400,
                color: isCorrectOption ? Colors.white : textColor,
              ),
            ),
          ),
          if (isCorrectOption)
            const Icon(Icons.check_circle_rounded, size: 16, color: AppColors.success)
          else if (isUserChoice)
            const Icon(Icons.cancel_rounded, size: 16, color: AppColors.error),
        ],
      ),
    );
  }
}
