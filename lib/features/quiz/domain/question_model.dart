/// Represents a single bilingual question in Kerala PSC Health Inspector exam
class QuestionModel {
  final String id;
  final String questionEnglish;
  final String questionMalayalam;
  final List<String> optionsEnglish;
  final List<String> optionsMalayalam;
  final int correctOptionIndex; // 0 for A, 1 for B, 2 for C, 3 for D
  final String explanationEnglish;
  final String explanationMalayalam;
  final String topicTag;

  const QuestionModel({
    required this.id,
    required this.questionEnglish,
    required this.questionMalayalam,
    required this.optionsEnglish,
    required this.optionsMalayalam,
    required this.correctOptionIndex,
    required this.explanationEnglish,
    required this.explanationMalayalam,
    required this.topicTag,
  });

  factory QuestionModel.fromJson(Map<String, dynamic> json) {
    return QuestionModel(
      id: json['id'] as String,
      questionEnglish: json['question_english'] as String,
      questionMalayalam: json['question_malayalam'] as String,
      optionsEnglish: List<String>.from(json['options_english'] as List),
      optionsMalayalam: List<String>.from(json['options_malayalam'] as List),
      correctOptionIndex: json['correct_option_index'] as int,
      explanationEnglish: json['explanation_english'] as String? ?? '',
      explanationMalayalam: json['explanation_malayalam'] as String? ?? '',
      topicTag: json['topic_tag'] as String? ?? 'General Public Health',
    );
  }
}
