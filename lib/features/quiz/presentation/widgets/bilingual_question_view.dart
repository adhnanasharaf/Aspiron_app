import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/theme/malayalam_typography.dart';
import '../../domain/question_model.dart';
import 'option_radio_tile.dart';

class BilingualQuestionView extends StatelessWidget {
  final int questionNumber;
  final int totalQuestions;
  final QuestionModel question;
  final int? selectedOptionIndex;
  final bool isMalayalamPrimary;
  final ValueChanged<int> onOptionSelected;

  const BilingualQuestionView({
    Key? key,
    required this.questionNumber,
    required this.totalQuestions,
    required this.question,
    required this.selectedOptionIndex,
    required this.isMalayalamPrimary,
    required this.onOptionSelected,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 18.0, vertical: 12.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Question Header & Topic Tag
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.surfaceElevated,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColors.borderDark),
                ),
                child: Text(
                  'QUESTION $questionNumber OF $totalQuestions',
                  style: GoogleFonts.robotoMono(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primaryAccent,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.primaryDark.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  question.topicTag,
                  style: GoogleFonts.inter(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: AppColors.pscGold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Question Card
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppColors.surfaceDark,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.borderDark),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Primary Malayalam Question
                Text(
                  question.questionMalayalam,
                  style: MalayalamTypography.malayalamTitle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 12),
                const Divider(color: AppColors.borderDark),
                const SizedBox(height: 8),

                // English Question Translation
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceElevated,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        'EN',
                        style: GoogleFonts.robotoMono(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textMuted,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        question.questionEnglish,
                        style: GoogleFonts.inter(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: AppColors.textSecondary,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Options Header
          Text(
            'Select Option (ഉത്തരം തിരഞ്ഞെടുക്കുക)',
            style: GoogleFonts.inter(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppColors.textMuted,
            ),
          ),
          const SizedBox(height: 12),

          // Options List (A, B, C, D)
          for (int i = 0; i < question.optionsEnglish.length; i++)
            OptionRadioTile(
              optionIndex: i,
              optionEnglish: question.optionsEnglish[i],
              optionMalayalam: question.optionsMalayalam[i],
              isSelected: selectedOptionIndex == i,
              onTap: () => onOptionSelected(i),
            ),
        ],
      ),
    );
  }
}
