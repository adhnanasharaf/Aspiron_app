import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/batch_repository.dart';
import '../domain/batch_model.dart';
import '../domain/lecture_model.dart';
import '../domain/module_model.dart';

final batchRepositoryProvider = Provider<BatchRepository>((ref) {
  return BatchRepository();
});

/// Async notifier for batch details and progress state
class BatchNotifier extends AsyncNotifier<BatchModel> {
  @override
  Future<BatchModel> build() async {
    final repository = ref.watch(batchRepositoryProvider);
    return repository.getEnrolledBatch();
  }

  /// Mark a lecture completed and recalculate progress
  void updateLectureProgress(String lectureId, double progressPercent, bool isCompleted) {
    if (state.value == null) return;
    final currentBatch = state.value!;

    final updatedModules = currentBatch.modules.map((module) {
      final updatedLectures = module.lectures.map((lecture) {
        if (lecture.id == lectureId) {
          return lecture.copyWith(
            progressPercent: progressPercent,
            isCompleted: isCompleted,
          );
        }
        return lecture;
      }).toList();

      final completedCount = updatedLectures.where((l) => l.isCompleted).length;
      return ModuleModel(
        id: module.id,
        batchId: module.batchId,
        title: module.title,
        titleMalayalam: module.titleMalayalam,
        description: module.description,
        sequenceOrder: module.sequenceOrder,
        totalLectures: module.totalLectures,
        completedLectures: completedCount,
        isLocked: module.isLocked,
        lectures: updatedLectures,
      );
    }).toList();

    int totalLecs = 0;
    int completedLecs = 0;
    for (final m in updatedModules) {
      totalLecs += m.totalLectures;
      completedLecs += m.completedLectures;
    }

    final newOverallProgress = totalLecs > 0 ? (completedLecs / totalLecs) : 0.0;

    state = AsyncData(
      BatchModel(
        id: currentBatch.id,
        code: currentBatch.code,
        title: currentBatch.title,
        titleMalayalam: currentBatch.titleMalayalam,
        targetExam: currentBatch.targetExam,
        validityDate: currentBatch.validityDate,
        overallProgress: newOverallProgress,
        totalModules: currentBatch.totalModules,
        completedModules: updatedModules.where((m) => m.progress >= 1.0).length,
        modules: updatedModules,
      ),
    );
  }

  /// Reload live batch from Supabase
  Future<void> refresh() async {
    state = const AsyncLoading();
    final repository = ref.read(batchRepositoryProvider);
    state = await AsyncValue.guard(() => repository.getEnrolledBatch());
  }
}

final batchControllerProvider =
    AsyncNotifierProvider<BatchNotifier, BatchModel>(() {
  return BatchNotifier();
});

/// Selected lecture state provider for player navigation
final selectedLectureProvider = StateProvider<LectureModel?>((ref) => null);
