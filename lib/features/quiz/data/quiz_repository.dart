import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../../../core/constants/supabase_config.dart';
import '../domain/question_model.dart';
import '../domain/quiz_model.dart';

/// Repository providing authentic Kerala PSC Health Inspector Gr.II mock exams from Supabase
class QuizRepository {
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

  Future<QuizModel> getHealthInspectorMockQuiz({String? batchId}) async {
    try {
      String quizId = 'kpsc_hi_mock_live';
      String quizTitle = 'Kerala PSC Health Inspector Gr.II Live Mock Test 2026';
      int durationMinutes = 15;
      double positiveMark = 1.0;
      double negativeMark = 0.33;
      List<dynamic> rawQuestions = [];

      // 1. Fetch latest published mock test for the student's enrolled batch
      if (batchId != null && batchId.isNotEmpty) {
        final quizRes = await _dio.get(
          '$supabaseUrl/rest/v1/quizzes',
          queryParameters: {
            'select': '*',
            'batch_id': 'eq.$batchId',
            'is_published': 'eq.true',
            'order': 'created_at.desc',
            'limit': '1',
          },
        );

        if (quizRes.statusCode == 200 &&
            quizRes.data is List &&
            (quizRes.data as List).isNotEmpty) {
          final qz = (quizRes.data as List).first;
          quizId = qz['id'] ?? quizId;
          quizTitle = qz['title'] ?? quizTitle;
          durationMinutes = (qz['duration_minutes'] as num?)?.toInt() ?? 15;
          positiveMark = (qz['positive_mark'] as num?)?.toDouble() ?? 1.0;
          negativeMark = (qz['negative_mark'] as num?)?.toDouble() ?? 0.33;

          // 2. Fetch questions linked to this specific mock test
          final linkedRes = await _dio.get(
            '$supabaseUrl/rest/v1/quiz_questions',
            queryParameters: {
              'select': 'order_index,questions(*)',
              'quiz_id': 'eq.$quizId',
              'order': 'order_index.asc',
            },
          );

          if (linkedRes.statusCode == 200 && linkedRes.data is List) {
            rawQuestions = (linkedRes.data as List)
                .map((row) => row['questions'])
                .where((q) => q != null)
                .toList();
          }
        }
      }

      // 3. Fallback to general question bank if no linked questions exist yet
      if (rawQuestions.isEmpty) {
        final response = await _dio.get(
          '$supabaseUrl/rest/v1/questions',
          queryParameters: {
            'select': '*',
            'order': 'unit_number.asc,created_at.asc',
          },
        );
        if (response.statusCode == 200 && response.data is List) {
          rawQuestions = response.data as List;
        }
      }

      if (rawQuestions.isNotEmpty) {
        final List<QuestionModel> questions = [];

        for (final q in rawQuestions) {
          final optionsJson = q['options'] as List? ?? [];
          final optionsEn = optionsJson.map((o) => (o['en'] ?? '').toString()).toList();
          final optionsMl = optionsJson.map((o) => (o['ml'] ?? '').toString()).toList();

          questions.add(
            QuestionModel(
              id: q['id'] ?? '',
              questionEnglish: q['question_en'] ?? '',
              questionMalayalam: q['question_ml'] ?? '',
              optionsEnglish: optionsEn,
              optionsMalayalam: optionsMl,
              correctOptionIndex: (q['correct_option_index'] ?? 0) as int,
              explanationEnglish: q['explanation_en'] ?? '',
              explanationMalayalam: q['explanation_ml'] ?? '',
              topicTag: q['topic'] ?? 'Unit ${q['unit_number']}',
            ),
          );
        }

        return QuizModel(
          id: quizId,
          title: quizTitle,
          titleMalayalam: 'ഹെൽത്ത് ഇൻസ്പെക്ടർ ഗ്രേഡ് II ലൈവ് മോഡൽ പരീക്ഷ',
          category: 'Health Services / Municipal Common Service',
          durationMinutes: durationMinutes,
          marksPerQuestion: positiveMark,
          negativeMarksPerQuestion: negativeMark,
          questions: questions,
        );
      }
    } catch (e) {
      debugPrint('[QuizRepository] Error fetching quiz/questions from Supabase: $e');
    }

    // Fallback to initial questions
    return _fallbackQuiz;
  }

  /// Check if the student has already submitted an attempt for this specific quiz
  Future<Map<String, dynamic>?> getExistingAttempt({
    required String studentId,
    required String quizId,
  }) async {
    final uuidRegex = RegExp(
      r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$',
    );
    if (!uuidRegex.hasMatch(studentId) || !uuidRegex.hasMatch(quizId)) {
      return null;
    }

    try {
      final response = await _dio.get(
        '$supabaseUrl/rest/v1/student_quiz_attempts',
        queryParameters: {
          'select': '*',
          'student_id': 'eq.$studentId',
          'quiz_id': 'eq.$quizId',
          'order': 'submitted_at.desc',
          'limit': '1',
        },
      );
      if (response.statusCode == 200 &&
          response.data is List &&
          (response.data as List).isNotEmpty) {
        return (response.data as List).first as Map<String, dynamic>;
      }
    } catch (e) {
      debugPrint('[QuizRepository] Error checking existing attempt: $e');
    }
    return null;
  }

  /// Persist student mock test attempt to Supabase `student_quiz_attempts`
  Future<void> submitQuizAttempt({
    required String studentId,
    String? quizId,
    required double score,
    required int correctCount,
    required int incorrectCount,
    required int skippedCount,
    required int timeTakenSeconds,
    required int cheatingViolationsCount,
  }) async {
    final uuidRegex = RegExp(
      r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$',
    );
    if (!uuidRegex.hasMatch(studentId)) {
      debugPrint('[QuizRepository] Skipping attempt upload: invalid student UUID ($studentId)');
      return;
    }

    try {
      final payload = <String, dynamic>{
        'student_id': studentId,
        'score': double.parse(score.toStringAsFixed(2)),
        'correct_count': correctCount,
        'incorrect_count': incorrectCount,
        'skipped_count': skippedCount,
        'time_taken_seconds': timeTakenSeconds,
        'cheating_violations_count': cheatingViolationsCount,
      };
      if (quizId != null && uuidRegex.hasMatch(quizId)) {
        payload['quiz_id'] = quizId;
      }

      await _dio.post(
        '$supabaseUrl/rest/v1/student_quiz_attempts',
        data: payload,
      );
      debugPrint('[QuizRepository] Quiz attempt saved to Supabase for student $studentId');
    } catch (e) {
      debugPrint('[QuizRepository] Failed to save quiz attempt to Supabase: $e');
    }
  }

  static const QuizModel _fallbackQuiz = QuizModel(
    id: 'kpsc_hi_mock_01',
    title: 'Kerala PSC Health Inspector Gr.II Full Mock Test 2026',
    titleMalayalam: 'ഹെൽത്ത് ഇൻസ്പെക്ടർ ഗ്രേഡ് II മോഡൽ പരീക്ഷ 2026',
    category: 'Health Services / Municipal Common Service',
    durationMinutes: 15,
    marksPerQuestion: 1.0,
    negativeMarksPerQuestion: 0.33,
    questions: [],
  );
}
