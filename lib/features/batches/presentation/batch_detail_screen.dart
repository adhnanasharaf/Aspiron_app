import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/theme/malayalam_typography.dart';
import '../../player/domain/video_source.dart';
import '../../player/presentation/secure_player_screen.dart';
import '../domain/lecture_model.dart';
import '../domain/module_model.dart';
import 'batch_controller.dart';
import 'widgets/lecture_tile.dart';

class BatchDetailScreen extends ConsumerWidget {
  final ModuleModel module;

  const BatchDetailScreen({Key? key, required this.module}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: AppColors.backgroundDark,
      appBar: AppBar(
        backgroundColor: AppColors.surfaceDark,
        elevation: 0,
        title: Text(
          'Module 0${module.sequenceOrder} Lectures',
          style: GoogleFonts.inter(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(18.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Module Header Card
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
                  Text(
                    module.title,
                    style: GoogleFonts.inter(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  if (module.titleMalayalam.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      module.titleMalayalam,
                      style: MalayalamTypography.malayalamTitle(
                        fontSize: 14,
                        color: AppColors.primaryAccent,
                      ),
                    ),
                  ],
                  const SizedBox(height: 10),
                  Text(
                    module.description,
                    style: GoogleFonts.inter(
                      fontSize: 13,
                      height: 1.4,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      const Icon(Icons.video_library_outlined, size: 16, color: AppColors.primaryLight),
                      const SizedBox(width: 6),
                      Expanded(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text(
                            '${module.lectures.length} Recorded Masterclasses',
                            style: GoogleFonts.inter(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Icon(Icons.security, size: 14, color: AppColors.pscGold),
                      const SizedBox(width: 4),
                      Flexible(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerRight,
                          child: Text(
                            'HLS Encrypted Stream',
                            style: GoogleFonts.inter(
                              fontSize: 11,
                              color: AppColors.pscGold,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            Text(
              'Recorded Classes & Study Notes',
              style: GoogleFonts.inter(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 12),

            // Lecture List
            ...module.lectures.map(
              (lecture) => LectureTile(
                lecture: lecture,
                onPlay: () => _playLecture(context, ref, lecture),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _playLecture(BuildContext context, WidgetRef ref, LectureModel lecture) {
    ref.read(selectedLectureProvider.notifier).state = lecture;

    final videoSource = VideoSource(
      id: lecture.id,
      title: lecture.title,
      titleMalayalam: lecture.titleMalayalam,
      hlsStreamUrl: lecture.videoUrl,
      duration: lecture.duration,
    );

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (ctx) => SecurePlayerScreen(videoSource: videoSource),
      ),
    );
  }
}
