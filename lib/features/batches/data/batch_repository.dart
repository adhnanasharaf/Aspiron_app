import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../../../core/constants/supabase_config.dart';
import '../domain/batch_model.dart';
import '../domain/lecture_model.dart';
import '../domain/module_model.dart';

/// Repository providing syllabus modules and lectures from live Supabase cloud database
class BatchRepository {
  static const String supabaseUrl = SupabaseConfig.supabaseUrl;
  static const String supabaseKey = SupabaseConfig.supabaseKey;

  final Dio _dio = Dio(BaseOptions(
    headers: {
      'apikey': supabaseKey,
      'Authorization': 'Bearer $supabaseKey',
      'Content-Type': 'application/json',
    },
    connectTimeout: const Duration(seconds: 10),
    receiveTimeout: const Duration(seconds: 10),
  ));

  /// Fetch currently enrolled batch with full live syllabus hierarchy from Supabase
  Future<BatchModel> getEnrolledBatch({String batchCode = 'HI-REG-2026'}) async {
    try {
      final response = await _dio.get(
        '$supabaseUrl/rest/v1/batches',
        queryParameters: {
          'code': 'eq.$batchCode',
          'select': '*,modules(*,lectures(*))',
        },
      );

      if (response.statusCode == 200 && response.data is List && (response.data as List).isNotEmpty) {
        final batchData = (response.data as List).first as Map<String, dynamic>;
        final rawModules = (batchData['modules'] as List? ?? []);

        // Sort modules by unit_number ascending
        rawModules.sort((a, b) => ((a['unit_number'] ?? 0) as int).compareTo((b['unit_number'] ?? 0) as int));

        final List<ModuleModel> parsedModules = [];

        for (final m in rawModules) {
          final rawLectures = (m['lectures'] as List? ?? []);
          rawLectures.sort((a, b) => ((a['order_index'] ?? 0) as int).compareTo((b['order_index'] ?? 0) as int));

          final lectures = rawLectures.map((l) {
            final durationSecs = (l['duration_seconds'] ?? 1800) as int;
            final mins = (durationSecs / 60).round();

            return LectureModel(
              id: l['id'] ?? '',
              moduleId: l['module_id'] ?? '',
              title: l['title'] ?? '',
              titleMalayalam: l['title_ml'] ?? '',
              duration: '$mins mins',
              durationSeconds: durationSecs,
              videoUrl: l['video_url'] ?? '',
              pdfNotesUrl: l['pdf_url'] ?? '',
              pdfNotesTitle: l['pdf_url'] != null ? '${l['title']} - Study Notes.pdf' : '',
              progressPercent: (l['is_completed'] == true) ? 1.0 : 0.0,
              isCompleted: l['is_completed'] == true,
              sequenceOrder: l['order_index'] ?? 1,
            );
          }).toList();

          parsedModules.add(
            ModuleModel(
              id: m['id'] ?? '',
              batchId: m['batch_id'] ?? '',
              title: m['title'] ?? '',
              titleMalayalam: m['title_ml'] ?? '',
              description: m['description'] ?? '',
              sequenceOrder: m['order_index'] ?? 1,
              totalLectures: lectures.length,
              completedLectures: lectures.where((l) => l.isCompleted).length,
              isLocked: false,
              lectures: lectures,
            ),
          );
        }

        final totalLecs = parsedModules.fold<int>(0, (acc, m) => acc + m.totalLectures);
        final completedLecs = parsedModules.fold<int>(0, (acc, m) => acc + m.completedLectures);
        final progress = totalLecs > 0 ? (completedLecs / totalLecs) : 0.0;

        return BatchModel(
          id: batchData['id'] ?? '',
          code: batchData['code'] ?? '',
          title: batchData['name'] ?? '',
          titleMalayalam: 'ഹെൽത്ത് ഇൻസ്പെക്ടർ റഗുലർ ബാച്ച് 2026',
          targetExam: 'Kerala PSC Health Inspector Gr.II (Municipal / Health Services)',
          validityDate: batchData['end_date'] ?? '31 Dec 2026',
          overallProgress: progress,
          totalModules: parsedModules.length,
          completedModules: parsedModules.where((m) => m.completedLectures == m.totalLectures && m.totalLectures > 0).length,
          modules: parsedModules,
        );
      }
    } catch (e) {
      debugPrint('[BatchRepository] Error loading from live Supabase: $e');
    }

    // Fallback if offline or network error
    return _fallbackBatch;
  }

  static final BatchModel _fallbackBatch = BatchModel(
    id: '',
    code: 'NO-BATCH',
    title: 'No Batches Found',
    titleMalayalam: 'ബാച്ചുകൾ ലഭ്യമല്ല',
    targetExam: 'Kerala PSC Health Inspector Gr.II',
    validityDate: 'N/A',
    overallProgress: 0.0,
    totalModules: 0,
    completedModules: 0,
    modules: [],
  );
}
