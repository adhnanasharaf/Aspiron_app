import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/constants/app_colors.dart';

/// Full-screen solid blackout overlay displayed when Screen Recording, AirPlay,
/// or external capture is detected.
class ScreenCaptureWarningOverlay extends StatelessWidget {
  final VoidCallback? onDismissRetry;

  const ScreenCaptureWarningOverlay({
    Key? key,
    this.onDismissRetry,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: double.infinity,
      color: AppColors.securityBlackout,
      padding: const EdgeInsets.all(28.0),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: AppColors.errorContainer.withOpacity(0.4),
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.error, width: 2),
              ),
              child: const Icon(
                Icons.videocam_off_rounded,
                size: 48,
                color: AppColors.error,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'SECURITY PROTOCOL ACTIVATED',
              style: GoogleFonts.robotoMono(
                fontSize: 13,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.5,
                color: AppColors.error,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Screen recording/mirroring detected.\nPlayback suspended.',
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: Colors.white,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'In accordance with Aspiron Content Security & DRM policies, video playback is immediately halted while external recording, QuickTime capture, or AirPlay is active.\n\nPlease stop screen recording to resume.',
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(
                fontSize: 13,
                color: AppColors.textSecondary,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 24),
            if (onDismissRetry != null)
              ElevatedButton.icon(
                onPressed: onDismissRetry,
                icon: const Icon(Icons.refresh_rounded, size: 18),
                label: const Text('Re-verify Capture Status'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.surfaceElevated,
                  foregroundColor: Colors.white,
                  side: const BorderSide(color: AppColors.borderDark),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
