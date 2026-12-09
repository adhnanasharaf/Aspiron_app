import 'module_model.dart';

/// Represents an Enrolled Batch
class BatchModel {
  final String id;
  final String code;
  final String title;
  final String titleMalayalam;
  final String targetExam;
  final String validityDate;
  final double overallProgress;
  final int totalModules;
  final int completedModules;
  final List<ModuleModel> modules;

  const BatchModel({
    required this.id,
    required this.code,
    required this.title,
    required this.titleMalayalam,
    required this.targetExam,
    required this.validityDate,
    required this.overallProgress,
    required this.totalModules,
    required this.completedModules,
    this.modules = const [],
  });

  factory BatchModel.fromJson(Map<String, dynamic> json) {
    final modulesRaw = json['modules'] as List<dynamic>? ?? [];
    final moduleList =
        modulesRaw.map((e) => ModuleModel.fromJson(e as Map<String, dynamic>)).toList();

    return BatchModel(
      id: json['id'] as String,
      code: json['code'] as String,
      title: json['title'] as String,
      titleMalayalam: json['title_malayalam'] as String? ?? '',
      targetExam: json['target_exam'] as String? ?? 'Kerala PSC Health Inspector Gr.II',
      validityDate: json['validity_date'] as String? ?? '31 Dec 2026',
      overallProgress: (json['overall_progress'] as num?)?.toDouble() ?? 0.35,
      totalModules: json['total_modules'] as int? ?? moduleList.length,
      completedModules: json['completed_modules'] as int? ?? 1,
      modules: moduleList,
    );
  }
}
