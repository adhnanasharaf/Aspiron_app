import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:video_player/video_player.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/network/session_heartbeat_service.dart';
import '../../../core/security/native_security_channel.dart';
import '../../../core/security/watermark_widget.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../batches/presentation/batch_controller.dart';
import '../domain/video_source.dart';
import 'widgets/playback_controls_overlay.dart';
import 'widgets/screen_capture_warning_overlay.dart';

class SecurePlayerScreen extends ConsumerStatefulWidget {
  final VideoSource videoSource;

  const SecurePlayerScreen({Key? key, required this.videoSource}) : super(key: key);

  @override
  ConsumerState<SecurePlayerScreen> createState() => _SecurePlayerScreenState();
}

class _SecurePlayerScreenState extends ConsumerState<SecurePlayerScreen> {
  late VideoPlayerController _videoController;
  late SessionHeartbeatService _heartbeatService;
  bool _isInitialized = false;
  bool _hasError = false;
  String _errorMessage = '';
  bool _showControls = true;
  Timer? _controlsDismissTimer;
  bool _isFullScreen = false;
  double _playbackSpeed = 1.0;
  late VideoQualityOption _selectedQuality;
  bool _isScreenCaptured = false;
  StreamSubscription<bool>? _captureSubscription;

  @override
  void initState() {
    super.initState();
    _selectedQuality = widget.videoSource.availableQualities.first;

    // 1. Initialize Heartbeat Service (60s session validator)
    final dioClient = ref.read(dioClientProvider);
    _heartbeatService = SessionHeartbeatService(
      dioClient: dioClient,
      onSessionTerminated: () {
        if (mounted) {
          _videoController.pause();
        }
      },
    );

    // 2. Initialize Native Video Player for HLS stream
    _initVideoPlayer(widget.videoSource.hlsStreamUrl);

    // 3. Listen to Native iOS screen capture stream
    final securityService = ref.read(nativeSecurityServiceProvider);
    _captureSubscription = securityService.captureStatusStream.listen((isCaptured) {
      if (mounted) {
        setState(() {
          _isScreenCaptured = isCaptured;
        });
        if (isCaptured) {
          _videoController.pause();
        }
      }
    });

    // Check initial capture status
    securityService.isScreenCaptured().then((captured) {
      if (mounted && captured) {
        setState(() {
          _isScreenCaptured = true;
        });
        _videoController.pause();
      }
    });
  }

  Future<void> _initVideoPlayer(String url) async {
    setState(() {
      _isInitialized = false;
      _hasError = false;
    });

    try {
      _videoController = VideoPlayerController.networkUrl(
        Uri.parse(url),
        videoPlayerOptions: VideoPlayerOptions(mixWithOthers: false),
      );

      await _videoController.initialize();
      _videoController.addListener(_videoListener);
      await _videoController.play();

      // Start 60-second session heartbeat
      _heartbeatService.start();

      if (mounted) {
        setState(() {
          _isInitialized = true;
        });
        _startControlsDismissTimer();
      }
    } catch (e) {
      debugPrint('[SecurePlayer] Initialization error: $e');
      if (mounted) {
        setState(() {
          _hasError = true;
          _errorMessage = 'Failed to load video stream: $e';
        });
      }
    }
  }

  void _videoListener() {
    if (mounted) {
      setState(() {});
      // Check if video completed (reach 90%+)
      final pos = _videoController.value.position.inSeconds;
      final dur = _videoController.value.duration.inSeconds;
      if (dur > 0 && pos / dur >= 0.9) {
        final selectedLecture = ref.read(selectedLectureProvider);
        if (selectedLecture != null) {
          ref.read(batchControllerProvider.notifier).updateLectureProgress(
                selectedLecture.id,
                1.0,
                true,
              );
        }
      }
    }
  }

  void _startControlsDismissTimer() {
    _controlsDismissTimer?.cancel();
    _controlsDismissTimer = Timer(const Duration(seconds: 4), () {
      if (mounted && _videoController.value.isPlaying) {
        setState(() {
          _showControls = false;
        });
      }
    });
  }

  void _toggleControls() {
    setState(() {
      _showControls = !_showControls;
    });
    if (_showControls) {
      _startControlsDismissTimer();
    }
  }

  void _toggleOrientation() {
    setState(() {
      _isFullScreen = !_isFullScreen;
    });

    if (_isFullScreen) {
      SystemChrome.setPreferredOrientations([
        DeviceOrientation.landscapeLeft,
        DeviceOrientation.landscapeRight,
      ]);
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    } else {
      SystemChrome.setPreferredOrientations([
        DeviceOrientation.portraitUp,
      ]);
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    }
  }

  void _onSpeedChange(double speed) {
    setState(() {
      _playbackSpeed = speed;
    });
    _videoController.setPlaybackSpeed(speed);
  }

  void _onQualityChange(VideoQualityOption quality) {
    setState(() {
      _selectedQuality = quality;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Switched quality to ${quality.label}'),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _seekRelative(int seconds) {
    final currentPos = _videoController.value.position;
    final newPos = currentPos + Duration(seconds: seconds);
    _videoController.seekTo(newPos);
    _startControlsDismissTimer();
  }

  @override
  void dispose() {
    _controlsDismissTimer?.cancel();
    _captureSubscription?.cancel();
    _heartbeatService.stop();
    _videoController.removeListener(_videoListener);
    _videoController.dispose();

    // Reset orientation
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
    ]);
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authControllerProvider);
    final user = authState.session?.user;
    final studentName = user?.name ?? 'Aspirant';
    final studentPhone = user?.phone ?? '9847123456';
    final batchCode = user?.batchCode ?? 'HI-REG-2026';

    return WillPopScope(
      onWillPop: () async {
        if (_isFullScreen) {
          _toggleOrientation();
          return false;
        }
        return true;
      },
      child: Scaffold(
        backgroundColor: Colors.black,
        body: SafeArea(
          top: !_isFullScreen,
          bottom: !_isFullScreen,
          child: _isScreenCaptured
              // ANTI-PIRACY SHIELD: Triggered when iOS AirPlay / Screen Recording is active
              ? ScreenCaptureWarningOverlay(
                  onDismissRetry: () async {
                    final captured = await ref
                        .read(nativeSecurityServiceProvider)
                        .isScreenCaptured();
                    if (mounted) {
                      setState(() {
                        _isScreenCaptured = captured;
                      });
                      if (!captured) {
                        _videoController.play();
                      }
                    }
                  },
                )
              : Stack(
                  fit: StackFit.expand,
                  children: [
                    // 1. Video Surface
                    if (_isInitialized)
                      GestureDetector(
                        onTap: _toggleControls,
                        child: Center(
                          child: AspectRatio(
                            aspectRatio: _videoController.value.aspectRatio,
                            child: VideoPlayer(_videoController),
                          ),
                        ),
                      )
                    else if (_hasError)
                      Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.error_outline_rounded, color: AppColors.error, size: 48),
                            const SizedBox(height: 12),
                            Text(
                              _errorMessage,
                              textAlign: TextAlign.center,
                              style: GoogleFonts.inter(color: Colors.white, fontSize: 13),
                            ),
                            const SizedBox(height: 16),
                            ElevatedButton.icon(
                              onPressed: () => _initVideoPlayer(widget.videoSource.hlsStreamUrl),
                              icon: const Icon(Icons.refresh),
                              label: const Text('Retry Playback'),
                            ),
                          ],
                        ),
                      )
                    else
                      const Center(
                        child: CircularProgressIndicator(color: AppColors.primaryAccent),
                      ),

                    // 2. DYNAMIC FORENSIC WATERMARK OVERLAY (Non-intrusive 5s wandering coordinates)
                    if (_isInitialized)
                      Positioned.fill(
                        child: ForensicWatermarkOverlay(
                          studentName: studentName,
                          phoneNumber: studentPhone,
                          batchCode: batchCode,
                          opacity: 0.20,
                        ),
                      ),

                    // 3. Playback Controls Overlay (Hideable)
                    if (_isInitialized)
                      Positioned.fill(
                        child: PlaybackControlsOverlay(
                          controller: _videoController,
                          videoSource: widget.videoSource,
                          isVisible: _showControls,
                          isFullScreen: _isFullScreen,
                          playbackSpeed: _playbackSpeed,
                          selectedQuality: _selectedQuality,
                          onTogglePlay: () {
                            if (_videoController.value.isPlaying) {
                              _videoController.pause();
                            } else {
                              _videoController.play();
                            }
                            _startControlsDismissTimer();
                          },
                          onToggleOrientation: _toggleOrientation,
                          onSpeedChange: _onSpeedChange,
                          onQualityChange: _onQualityChange,
                          onSeekBack10: () => _seekRelative(-10),
                          onSeekForward10: () => _seekRelative(10),
                        ),
                      ),
                  ],
                ),
        ),
      ),
    );
  }
}
