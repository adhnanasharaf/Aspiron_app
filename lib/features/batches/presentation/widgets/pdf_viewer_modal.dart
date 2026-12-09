import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/security/watermark_widget.dart';
import '../../../auth/presentation/auth_controller.dart';
import '../../domain/lecture_model.dart';

/// Secure In-App PDF Notes Preview Modal with Forensic Watermark
class PdfViewerModal extends ConsumerWidget {
  final LectureModel lecture;

  const PdfViewerModal({Key? key, required this.lecture}) : super(key: key);

  static void show(BuildContext context, LectureModel lecture) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => PdfViewerModal(lecture: lecture),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authControllerProvider);
    final user = authState.session?.user;
    final studentName = user?.name ?? 'Aspirant';
    final studentPhone = user?.phone ?? '9847123456';
    final batchCode = user?.batchCode ?? 'HI-REG-2026';

    return Container(
      height: MediaQuery.of(context).size.height * 0.85,
      decoration: const BoxDecoration(
        color: AppColors.backgroundDark,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        children: [
          // Header Bar
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: const BoxDecoration(
              color: AppColors.surfaceDark,
              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              border: Border(bottom: BorderSide(color: AppColors.borderDark)),
            ),
            child: Row(
              children: [
                const Icon(Icons.picture_as_pdf_rounded, color: AppColors.error, size: 24),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        lecture.pdfNotesTitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.inter(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      Text(
                        'Secure Document • Read Only Mode',
                        style: GoogleFonts.inter(
                          fontSize: 11,
                          color: AppColors.primaryAccent,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close, color: AppColors.textSecondary),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
          ),

          // PDF Body with Forensic Watermark Overlay
          Expanded(
            child: Stack(
              children: [
                // Simulated High-Yield Study Notes Content
                SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceElevated,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.borderDark),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: AppColors.primaryDark,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                'KERALA PSC HI HIGH-YIELD NOTES',
                                style: GoogleFonts.inter(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                            const Spacer(),
                            Text(
                              'PAGE 1 OF 3',
                              style: GoogleFonts.inter(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textMuted,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          lecture.title,
                          style: GoogleFonts.inter(
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 12),
                        const Divider(color: AppColors.borderDark),
                        const SizedBox(height: 12),
                        _buildNoteSection(
                          '1. Kerala Public Health Act Highlights:',
                          '• Enacted to unify and consolidate laws relating to public health in Kerala.\n• Empowers Health Inspectors to inspect food establishments, issue sanitary certificates, and enforce quarantine measures.\n• Penalties for violation of vector-control notices under municipal bye-laws.',
                        ),
                        const SizedBox(height: 14),
                        _buildNoteSection(
                          '2. Key Exam Mnemonics & Formulas:',
                          '• Water chlorination dosage calculation:\n  Chlorine Required (g) = (Volume in Litres × Dose in ppm) / (Strength of Bleaching Powder % × 10)\n• Orthotolidine Arsenite (OTA) test determines Free & Combined Chlorine separately.',
                        ),
                        const SizedBox(height: 14),
                        _buildNoteSection(
                          '3. Expected PSC Multiple Choice Focal Points:',
                          '• Minimum contact time for chlorination of drinking water = 30 minutes.\n• Recommended residual chlorine at consumer tap = 0.5 mg/L.\n• Breteau Index = Number of positive containers per 100 houses inspected.',
                        ),
                      ],
                    ),
                  ),
                ),

                // Watermark overlay protecting the document against screenshot/photo capture
                Positioned.fill(
                  child: ForensicWatermarkOverlay(
                    studentName: studentName,
                    phoneNumber: studentPhone,
                    batchCode: batchCode,
                    opacity: 0.18,
                  ),
                ),
              ],
            ),
          ),

          // Bottom Bar
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            decoration: const BoxDecoration(
              color: AppColors.surfaceDark,
              border: Border(top: BorderSide(color: AppColors.borderDark)),
            ),
            child: Row(
              children: [
                const Icon(Icons.lock_rounded, size: 16, color: AppColors.pscGold),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Protected PDF. Export and external copying are restricted.',
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
                TextButton.icon(
                  icon: const Icon(Icons.check_circle_outline, size: 16, color: AppColors.primaryLight),
                  label: Text('Mark Read', style: GoogleFonts.inter(color: AppColors.primaryLight)),
                  onPressed: () {
                    Navigator.of(context).pop();
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Notes marked as completed!'),
                        duration: Duration(seconds: 2),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNoteSection(String heading, String body) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          heading,
          style: GoogleFonts.inter(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: AppColors.primaryAccent,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          body,
          style: GoogleFonts.inter(
            fontSize: 13,
            height: 1.5,
            color: AppColors.textPrimary,
          ),
        ),
      ],
    );
  }
}
