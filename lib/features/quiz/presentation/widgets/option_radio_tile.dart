import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/theme/malayalam_typography.dart';

class OptionRadioTile extends StatelessWidget {
  final int optionIndex; // 0 for A, 1 for B, 2 for C, 3 for D
  final String optionEnglish;
  final String optionMalayalam;
  final bool isSelected;
  final bool showMalayalamFirst;
  final VoidCallback onTap;

  const OptionRadioTile({
    Key? key,
    required this.optionIndex,
    required this.optionEnglish,
    required this.optionMalayalam,
    required this.isSelected,
    this.showMalayalamFirst = false,
    required this.onTap,
  }) : super(key: key);

  String get optionLetter {
    switch (optionIndex) {
      case 0:
        return 'A';
      case 1:
        return 'B';
      case 2:
        return 'C';
      case 3:
        return 'D';
      default:
        return '${optionIndex + 1}';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: isSelected
            ? AppColors.primaryDark.withOpacity(0.3)
            : AppColors.surfaceElevated,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isSelected ? AppColors.primaryLight : AppColors.borderDark,
          width: isSelected ? 1.8 : 1.0,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(14.0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Option Letter Badge (A, B, C, D)
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: isSelected ? AppColors.primary : AppColors.surfaceDark,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: isSelected ? AppColors.primaryLight : AppColors.borderDark,
                    ),
                  ),
                  child: Center(
                    child: Text(
                      optionLetter,
                      style: GoogleFonts.robotoMono(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: isSelected ? Colors.white : AppColors.textSecondary,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 14),

                // Bilingual Option Text
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Malayalam Option
                      Text(
                        optionMalayalam,
                        style: MalayalamTypography.malayalamOption(
                          fontSize: 14,
                          fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                          color: isSelected ? AppColors.primaryDark : AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 4),

                      // English Option
                      Text(
                        optionEnglish,
                        style: GoogleFonts.inter(
                          fontSize: 13,
                          fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                          color: isSelected ? AppColors.primaryAccent : AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),

                // Selection Radio Check
                Icon(
                  isSelected ? Icons.check_circle_rounded : Icons.radio_button_unchecked,
                  color: isSelected ? AppColors.primaryLight : AppColors.textMuted,
                  size: 22,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
