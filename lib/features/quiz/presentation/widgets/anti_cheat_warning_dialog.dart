import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/constants/app_colors.dart';

/// Warning dialog displayed when student exits full-screen or backgrounds app
class AntiCheatWarningDialog extends StatelessWidget {
  final int warningCount;
  final int maxWarnings;
  final VoidCallback onAcknowledge;

  const AntiCheatWarningDialog({
    Key? key,
    required this.warningCount,
    required this.maxWarnings,
    required this.onAcknowledge,
  }) : super(key: key);

  static Future<void> show({
    required BuildContext context,
    required int warningCount,
    required int maxWarnings,
    required VoidCallback onAcknowledge,
  }) {
    return showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AntiCheatWarningDialog(
        warningCount: warningCount,
        maxWarnings: maxWarnings,
        onAcknowledge: onAcknowledge,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isFinalWarning = warningCount >= maxWarnings;

    return WillPopScope(
      onWillPop: () async => false, // Prevent back dismissal
      child: Dialog(
        backgroundColor: AppColors.surfaceElevated,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: AppColors.error, width: 1.5),
        ),
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.errorContainer.withOpacity(0.5),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.warning_amber_rounded,
                  color: AppColors.error,
                  size: 40,
                ),
              ),
              const SizedBox(height: 18),
              Text(
                isFinalWarning
                    ? 'EXAM AUTO-SUBMISSION TRIGGERED'
                    : 'PROCTORING WARNING ($warningCount/$maxWarnings)',
                textAlign: TextAlign.center,
                style: GoogleFonts.robotoMono(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.0,
                  color: AppColors.error,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                isFinalWarning
                    ? 'Multiple app backgrounding or split-screen violations detected. Your test is being locked and submitted immediately.'
                    : 'Leaving the exam screen or backgrounding the application is strictly prohibited under Kerala PSC online proctoring rules.\n\nNext violation will trigger automatic final submission.',
                textAlign: TextAlign.center,
                style: GoogleFonts.inter(
                  fontSize: 13,
                  height: 1.4,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                    onAcknowledge();
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.error,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  child: Text(
                    isFinalWarning ? 'View Evaluation Results' : 'I Understand & Return to Exam',
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
