import 'lecture_model.dart';

/// Represents a syllabus unit/module in Kerala PSC Health Inspector preparation
class ModuleModel {
  final String id;
  final String batchId;
  final String title;
  final String titleMalayalam;
  final String description;
  final int sequenceOrder;
  final int totalLectures;
  final int completedLectures;
  final bool isLocked;
  final List<LectureModel> lectures;

  const ModuleModel({
    required this.id,
    required this.batchId,
    required this.title,
    required this.titleMalayalam,
    required this.description,
    required this.sequenceOrder,
    required this.totalLectures,
    required this.completedLectures,
    this.isLocked = false,
    this.lectures = const [],
  });

  double get progress =>
      totalLectures > 0 ? (completedLectures / totalLectures).clamp(0.0, 1.0) : 0.0;

  factory ModuleModel.fromJson(Map<String, dynamic> json) {
    final lecturesRaw = json['lectures'] as List<dynamic>? ?? [];
    final lectureList =
        lecturesRaw.map((e) => LectureModel.fromJson(e as Map<String, dynamic>)).toList();

    return ModuleModel(
      id: json['id'] as String,
      batchId: json['batch_id'] as String? ?? 'batch_kpsc_hi_2026',
      title: json['title'] as String,
      titleMalayalam: json['title_malayalam'] as String? ?? '',
      description: json['description'] as String? ?? '',
      sequenceOrder: json['sequence_order'] as int? ?? 1,
      totalLectures: json['total_lectures'] as int? ?? lectureList.length,
      completedLectures: json['completed_lectures'] as int? ?? 0,
      isLocked: json['is_locked'] as bool? ?? false,
      lectures: lectureList,
    );
  }
}
