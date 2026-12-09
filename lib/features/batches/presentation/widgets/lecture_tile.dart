import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/theme/malayalam_typography.dart';
import '../../domain/lecture_model.dart';
import '../batch_controller.dart';
import 'pdf_viewer_modal.dart';

class LectureTile extends ConsumerWidget {
  final LectureModel lecture;
  final VoidCallback onPlay;

  const LectureTile({
    Key? key,
    required this.lecture,
    required this.onPlay,
  }) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isCompleted = lecture.isCompleted;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppColors.surfaceElevated,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isCompleted
              ? AppColors.primaryDark.withOpacity(0.6)
              : AppColors.borderDark,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: lecture.isLocked ? null : onPlay,
          child: Padding(
            padding: const EdgeInsets.all(14.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Sequence & Play Icon Badge
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: isCompleted
                            ? AppColors.primaryContainer.withOpacity(0.6)
                            : AppColors.surfaceDark,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: isCompleted
                              ? AppColors.primaryLight
                              : AppColors.borderDark,
                        ),
                      ),
                      child: Center(
                        child: lecture.isLocked
                            ? const Icon(Icons.lock_rounded, size: 20, color: AppColors.textMuted)
                            : Icon(
                                isCompleted
                                    ? Icons.check_circle_rounded
                                    : Icons.play_arrow_rounded,
                                size: 24,
                                color: isCompleted
                                    ? AppColors.primaryLight
                                    : AppColors.primaryAccent,
                              ),
                      ),
                    ),
                    const SizedBox(width: 12),

                    // Titles & Duration
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            lecture.title,
                            style: GoogleFonts.inter(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: lecture.isLocked ? AppColors.textMuted : AppColors.textPrimary,
                            ),
                          ),
                          if (lecture.titleMalayalam.isNotEmpty) ...[
                            const SizedBox(height: 2),
                            Text(
                              lecture.titleMalayalam,
                              style: MalayalamTypography.malayalamBody(
                                fontSize: 12,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                          const SizedBox(height: 6),
                          Row(
                            children: [
                              const Icon(Icons.access_time_rounded, size: 13, color: AppColors.textMuted),
                              const SizedBox(width: 4),
                              Text(
                                lecture.duration,
                                style: GoogleFonts.inter(
                                  fontSize: 12,
                                  color: AppColors.textMuted,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: AppColors.primaryDark.withOpacity(0.3),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  'HLS HD',
                                  style: GoogleFonts.robotoMono(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.primaryAccent,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),

                // Progress Bar
                if (!lecture.isLocked) ...[
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: lecture.progressPercent,
                      backgroundColor: AppColors.surfaceDark,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        isCompleted ? AppColors.primaryLight : AppColors.secondaryLight,
                      ),
                      minHeight: 4,
                    ),
                  ),
                  const SizedBox(height: 10),
                ],

                // Action Bar (PDF Notes button)
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    if (lecture.pdfNotesUrl.isNotEmpty) ...[
                      InkWell(
                        onTap: () => PdfViewerModal.show(context, lecture),
                        borderRadius: BorderRadius.circular(8),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(
                            color: AppColors.surfaceDark,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: AppColors.borderDark),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.description_outlined, size: 14, color: AppColors.pscGold),
                              const SizedBox(width: 6),
                              Text(
                                'Study Notes',
                                style: GoogleFonts.inter(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.pscGold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                    ],

                    ElevatedButton.icon(
                      onPressed: lecture.isLocked ? null : onPlay,
                      icon: Icon(
                        isCompleted ? Icons.replay_rounded : Icons.play_arrow_rounded,
                        size: 16,
                      ),
                      label: Text(
                        isCompleted ? 'Replay' : 'Watch Class',
                        style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w700),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: isCompleted ? AppColors.surfaceDark : AppColors.primary,
                        foregroundColor: isCompleted ? AppColors.primaryLight : Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        side: isCompleted ? const BorderSide(color: AppColors.primary) : null,
                      ),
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
}
