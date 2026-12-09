import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/constants/app_colors.dart';
import '../../domain/video_source.dart';

class QualitySelectorSheet extends StatelessWidget {
  final List<VideoQualityOption> qualities;
  final VideoQualityOption selectedQuality;
  final ValueChanged<VideoQualityOption> onSelect;

  const QualitySelectorSheet({
    Key? key,
    required this.qualities,
    required this.selectedQuality,
    required this.onSelect,
  }) : super(key: key);

  static void show({
    required BuildContext context,
    required List<VideoQualityOption> qualities,
    required VideoQualityOption selectedQuality,
    required ValueChanged<VideoQualityOption> onSelect,
  }) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => QualitySelectorSheet(
        qualities: qualities,
        selectedQuality: selectedQuality,
        onSelect: onSelect,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 20),
      decoration: const BoxDecoration(
        color: AppColors.surfaceElevated,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20.0),
            child: Row(
              children: [
                const Icon(Icons.high_quality_rounded, color: AppColors.primaryLight),
                const SizedBox(width: 10),
                Text(
                  'Select Streaming Quality',
                  style: GoogleFonts.inter(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textWhite,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          const Divider(color: AppColors.borderDark),
          ...qualities.map(
            (quality) {
              final isSelected = quality.resolution == selectedQuality.resolution;
              return ListTile(
                leading: Icon(
                  isSelected ? Icons.radio_button_checked : Icons.radio_button_off,
                  color: isSelected ? AppColors.primaryLight : AppColors.textMuted,
                ),
                title: Text(
                  quality.label,
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                    color: isSelected ? AppColors.textWhite : AppColors.textSecondary,
                  ),
                ),
                trailing: quality.resolution == 'Auto'
                    ? Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: AppColors.primaryDark.withOpacity(0.4),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          'RECOMMENDED',
                          style: GoogleFonts.robotoMono(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: AppColors.primaryAccent,
                          ),
                        ),
                      )
                    : null,
                onTap: () {
                  onSelect(quality);
                  Navigator.of(context).pop();
                },
              );
            },
          ),
        ],
      ),
    );
  }
}
