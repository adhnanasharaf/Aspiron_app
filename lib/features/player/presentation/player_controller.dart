import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../domain/video_source.dart';

class PlayerState {
  final VideoSource? currentSource;
  final bool isPlaying;
  final bool isFullScreen;
  final double speed;
  final VideoQualityOption? selectedQuality;
  final bool isCaptureDetected;

  const PlayerState({
    this.currentSource,
    this.isPlaying = false,
    this.isFullScreen = false,
    this.speed = 1.0,
    this.selectedQuality,
    this.isCaptureDetected = false,
  });

  PlayerState copyWith({
    VideoSource? currentSource,
    bool? isPlaying,
    bool? isFullScreen,
    double? speed,
    VideoQualityOption? selectedQuality,
    bool? isCaptureDetected,
  }) {
    return PlayerState(
      currentSource: currentSource ?? this.currentSource,
      isPlaying: isPlaying ?? this.isPlaying,
      isFullScreen: isFullScreen ?? this.isFullScreen,
      speed: speed ?? this.speed,
      selectedQuality: selectedQuality ?? this.selectedQuality,
      isCaptureDetected: isCaptureDetected ?? this.isCaptureDetected,
    );
  }
}

class PlayerController extends StateNotifier<PlayerState> {
  PlayerController() : super(const PlayerState());

  void setVideoSource(VideoSource source) {
    state = state.copyWith(
      currentSource: source,
      selectedQuality: source.availableQualities.first,
    );
  }

  void setPlaying(bool isPlaying) {
    state = state.copyWith(isPlaying: isPlaying);
  }

  void setFullScreen(bool isFullScreen) {
    state = state.copyWith(isFullScreen: isFullScreen);
  }

  void setSpeed(double speed) {
    state = state.copyWith(speed: speed);
  }

  void setQuality(VideoQualityOption quality) {
    state = state.copyWith(selectedQuality: quality);
  }

  void setCaptureDetected(bool isCaptured) {
    state = state.copyWith(isCaptureDetected: isCaptured);
    if (isCaptured) {
      state = state.copyWith(isPlaying: false);
    }
  }
}

final playerControllerProvider =
    StateNotifierProvider<PlayerController, PlayerState>((ref) {
  return PlayerController();
});
