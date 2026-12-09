import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:video_player/video_player.dart';
import '../../../../core/constants/app_colors.dart';
import '../../domain/video_source.dart';
import 'quality_selector_sheet.dart';

class PlaybackControlsOverlay extends StatelessWidget {
  final VideoPlayerController controller;
  final VideoSource videoSource;
  final bool isVisible;
  final bool isFullScreen;
  final double playbackSpeed;
  final VideoQualityOption selectedQuality;
  final VoidCallback onTogglePlay;
  final VoidCallback onToggleOrientation;
  final ValueChanged<double> onSpeedChange;
  final ValueChanged<VideoQualityOption> onQualityChange;
  final VoidCallback onSeekBack10;
  final VoidCallback onSeekForward10;

  const PlaybackControlsOverlay({
    Key? key,
    required this.controller,
    required this.videoSource,
    required this.isVisible,
    required this.isFullScreen,
    required this.playbackSpeed,
    required this.selectedQuality,
    required this.onTogglePlay,
    required this.onToggleOrientation,
    required this.onSpeedChange,
    required this.onQualityChange,
    required this.onSeekBack10,
    required this.onSeekForward10,
  }) : super(key: key);

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final minutes = twoDigits(duration.inMinutes.remainder(60));
    final seconds = twoDigits(duration.inSeconds.remainder(60));
    if (duration.inHours > 0) {
      return '${twoDigits(duration.inHours)}:$minutes:$seconds';
    }
    return '$minutes:$seconds';
  }

  @override
  Widget build(BuildContext context) {
    if (!isVisible) return const SizedBox.shrink();

    final isPlaying = controller.value.isPlaying;
    final position = controller.value.position;
    final duration = controller.value.duration;

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.black.withOpacity(0.7),
            Colors.transparent,
            Colors.transparent,
            Colors.black.withOpacity(0.85),
          ],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          stops: const [0.0, 0.25, 0.7, 1.0],
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Top Header Row
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
            child: Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 20),
                  onPressed: () => Navigator.of(context).pop(),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        videoSource.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.inter(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                      if (videoSource.titleMalayalam.isNotEmpty)
                        Text(
                          videoSource.titleMalayalam,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.notoSansMalayalam(
                            fontSize: 11,
                            color: AppColors.primaryAccent,
                          ),
                        ),
                    ],
                  ),
                ),

                // Quality Selector Button
                InkWell(
                  onTap: () {
                    QualitySelectorSheet.show(
                      context: context,
                      qualities: videoSource.availableQualities,
                      selectedQuality: selectedQuality,
                      onSelect: onQualityChange,
                    );
                  },
                  borderRadius: BorderRadius.circular(6),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.white12,
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: Colors.white24),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.settings, size: 14, color: Colors.white),
                        const SizedBox(width: 4),
                        Text(
                          selectedQuality.resolution,
                          style: GoogleFonts.robotoMono(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Center Controls (10s Back, Play/Pause, 10s Forward)
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                iconSize: 36,
                icon: const Icon(Icons.replay_10_rounded, color: Colors.white),
                onPressed: onSeekBack10,
              ),
              const SizedBox(width: 24),
              Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.primary.withOpacity(0.9),
                ),
                child: IconButton(
                  iconSize: 48,
                  icon: Icon(
                    isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                    color: Colors.white,
                  ),
                  onPressed: onTogglePlay,
                ),
              ),
              const SizedBox(width: 24),
              IconButton(
                iconSize: 36,
                icon: const Icon(Icons.forward_10_rounded, color: Colors.white),
                onPressed: onSeekForward10,
              ),
            ],
          ),

          // Bottom Bar (Scrubber, Timings, Speed, Fullscreen)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Scrubber Slider
                SliderTheme(
                  data: SliderTheme.of(context).copyWith(
                    activeTrackColor: AppColors.primaryAccent,
                    inactiveTrackColor: Colors.white24,
                    thumbColor: AppColors.primaryAccent,
                    thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
                    trackHeight: 3.5,
                  ),
                  child: Slider(
                    value: position.inMilliseconds
                        .toDouble()
                        .clamp(0.0, duration.inMilliseconds.toDouble()),
                    min: 0.0,
                    max: duration.inMilliseconds.toDouble() > 0
                        ? duration.inMilliseconds.toDouble()
                        : 1.0,
                    onChanged: (val) {
                      controller.seekTo(Duration(milliseconds: val.toInt()));
                    },
                  ),
                ),

                Row(
                  children: [
                    Text(
                      '${_formatDuration(position)} / ${_formatDuration(duration)}',
                      style: GoogleFonts.robotoMono(
                        fontSize: 12,
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const Spacer(),

                    // Playback Speed Button
                    PopupMenuButton<double>(
                      initialValue: playbackSpeed,
                      onSelected: onSpeedChange,
                      color: AppColors.surfaceElevated,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.white10,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          '${playbackSpeed}x',
                          style: GoogleFonts.robotoMono(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: AppColors.primaryAccent,
                          ),
                        ),
                      ),
                      itemBuilder: (ctx) => [
                        for (double spd in [0.75, 1.0, 1.25, 1.5, 2.0])
                          PopupMenuItem<double>(
                            value: spd,
                            child: Text(
                              '${spd}x',
                              style: TextStyle(
                                color: spd == playbackSpeed ? AppColors.primaryAccent : Colors.white,
                                fontWeight: spd == playbackSpeed ? FontWeight.bold : FontWeight.normal,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(width: 14),

                    // Fullscreen Toggle Button
                    IconButton(
                      icon: Icon(
                        isFullScreen ? Icons.fullscreen_exit_rounded : Icons.fullscreen_rounded,
                        color: Colors.white,
                        size: 26,
                      ),
                      onPressed: onToggleOrientation,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
