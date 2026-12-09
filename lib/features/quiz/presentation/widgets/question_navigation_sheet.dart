import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/constants/app_colors.dart';

class QuestionNavigationSheet extends StatelessWidget {
  final int totalQuestions;
  final int currentQuestionIndex;
  final Map<int, int?> studentAnswers;
  final ValueChanged<int> onSelectQuestion;

  const QuestionNavigationSheet({
    Key? key,
    required this.totalQuestions,
    required this.currentQuestionIndex,
    required this.studentAnswers,
    required this.onSelectQuestion,
  }) : super(key: key);

  static void show({
    required BuildContext context,
    required int totalQuestions,
    required int currentQuestionIndex,
    required Map<int, int?> studentAnswers,
    required ValueChanged<int> onSelectQuestion,
  }) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => QuestionNavigationSheet(
        totalQuestions: totalQuestions,
        currentQuestionIndex: currentQuestionIndex,
        studentAnswers: studentAnswers,
        onSelectQuestion: onSelectQuestion,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final answeredCount = studentAnswers.values.where((v) => v != null).length;
    final remainingCount = totalQuestions - answeredCount;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: const BoxDecoration(
        color: AppColors.surfaceElevated,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Question Grid Navigator',
                style: GoogleFonts.inter(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              Row(
                children: [
                  _buildLegend(AppColors.primary, '$answeredCount Answered'),
                  const SizedBox(width: 12),
                  _buildLegend(AppColors.surfaceDark, '$remainingCount Pending'),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Divider(color: AppColors.borderDark),
          const SizedBox(height: 12),

          // Grid of Question Numbers
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: List.generate(totalQuestions, (index) {
              final isCurrent = index == currentQuestionIndex;
              final isAnswered = studentAnswers[index] != null;

              Color bgColor;
              Color borderColor;
              Color textColor;

              if (isCurrent) {
                bgColor = AppColors.pscGold.withOpacity(0.2);
                borderColor = AppColors.pscGold;
                textColor = AppColors.pscGold;
              } else if (isAnswered) {
                bgColor = AppColors.primaryDark;
                borderColor = AppColors.primaryLight;
                textColor = Colors.white;
              } else {
                bgColor = AppColors.surfaceDark;
                borderColor = AppColors.borderDark;
                textColor = AppColors.textSecondary;
              }

              return InkWell(
                onTap: () {
                  onSelectQuestion(index);
                  Navigator.of(context).pop();
                },
                borderRadius: BorderRadius.circular(10),
                child: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: bgColor,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: borderColor, width: isCurrent ? 2 : 1),
                  ),
                  child: Center(
                    child: Text(
                      '${index + 1}',
                      style: GoogleFonts.robotoMono(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: textColor,
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildLegend(Color color, String label) {
    return Row(
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: GoogleFonts.inter(
            fontSize: 11,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }
}
