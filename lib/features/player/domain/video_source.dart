/// Represents the video stream source details for Secure Player
class VideoSource {
  final String id;
  final String title;
  final String titleMalayalam;
  final String hlsStreamUrl;
  final String duration;
  final List<VideoQualityOption> availableQualities;

  const VideoSource({
    required this.id,
    required this.title,
    required this.titleMalayalam,
    required this.hlsStreamUrl,
    required this.duration,
    this.availableQualities = const [
      VideoQualityOption(label: 'Auto (Adaptive HLS)', resolution: 'Auto', bitrate: 0),
      VideoQualityOption(label: '1080p Full HD', resolution: '1080p', bitrate: 4500000),
      VideoQualityOption(label: '720p HD', resolution: '720p', bitrate: 2500000),
      VideoQualityOption(label: '480p SD (Data Saver)', resolution: '480p', bitrate: 1200000),
      VideoQualityOption(label: '360p Low', resolution: '360p', bitrate: 600000),
    ],
  });
}

class VideoQualityOption {
  final String label;
  final String resolution;
  final int bitrate;

  const VideoQualityOption({
    required this.label,
    required this.resolution,
    required this.bitrate,
  });
}
