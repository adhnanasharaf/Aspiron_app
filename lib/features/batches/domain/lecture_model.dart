/// Represents a recorded or live video lecture in a syllabus module
class LectureModel {
  final String id;
  final String moduleId;
  final String title;
  final String titleMalayalam;
  final String duration;
  final int durationSeconds;
  final String videoUrl; // HLS .m3u8 or sample stream
  final String pdfNotesUrl;
  final String pdfNotesTitle;
  final double progressPercent; // 0.0 to 1.0
  final bool isCompleted;
  final bool isLocked;
  final int sequenceOrder;

  const LectureModel({
    required this.id,
    required this.moduleId,
    required this.title,
    required this.titleMalayalam,
    required this.duration,
    required this.durationSeconds,
    required this.videoUrl,
    required this.pdfNotesUrl,
    required this.pdfNotesTitle,
    this.progressPercent = 0.0,
    this.isCompleted = false,
    this.isLocked = false,
    required this.sequenceOrder,
  });

  factory LectureModel.fromJson(Map<String, dynamic> json) {
    return LectureModel(
      id: json['id'] as String,
      moduleId: json['module_id'] as String,
      title: json['title'] as String,
      titleMalayalam: json['title_malayalam'] as String? ?? '',
      duration: json['duration'] as String,
      durationSeconds: json['duration_seconds'] as int? ?? 1800,
      videoUrl: json['video_url'] as String,
      pdfNotesUrl: json['pdf_notes_url'] as String? ?? '',
      pdfNotesTitle: json['pdf_notes_title'] as String? ?? 'Handwritten Revision Notes',
      progressPercent: (json['progress_percent'] as num?)?.toDouble() ?? 0.0,
      isCompleted: json['is_completed'] as bool? ?? false,
      isLocked: json['is_locked'] as bool? ?? false,
      sequenceOrder: json['sequence_order'] as int? ?? 1,
    );
  }

  LectureModel copyWith({
    double? progressPercent,
    bool? isCompleted,
  }) {
    return LectureModel(
      id: id,
      moduleId: moduleId,
      title: title,
      titleMalayalam: titleMalayalam,
      duration: duration,
      durationSeconds: durationSeconds,
      videoUrl: videoUrl,
      pdfNotesUrl: pdfNotesUrl,
      pdfNotesTitle: pdfNotesTitle,
      progressPercent: progressPercent ?? this.progressPercent,
      isCompleted: isCompleted ?? this.isCompleted,
      isLocked: isLocked,
      sequenceOrder: sequenceOrder,
    );
  }
}
