import 'package:flutter_test/flutter_test.dart';
import 'package:aspiron_app/core/constants/psc_rules.dart';

void main() {
  group('Kerala PSC Scoring Engine Tests', () {
    test('All correct answers yields full score', () {
      final score = PscRules.calculatePscScore(
        correctAnswers: 20,
        incorrectAnswers: 0,
      );
      expect(score, equals(20.0));
    });

    test('Deducts 0.33 marks per wrong answer accurately', () {
      // 10 correct (+10), 3 wrong (-0.99) -> 9.01
      final score = PscRules.calculatePscScore(
        correctAnswers: 10,
        incorrectAnswers: 3,
      );
      expect(score, equals(9.01));
    });

    test('Returns 0.0 when negative marks exceed correct marks', () {
      // 1 correct (+1), 5 wrong (-1.65) -> 0.0 (non-negative floor)
      final score = PscRules.calculatePscScore(
        correctAnswers: 1,
        incorrectAnswers: 5,
      );
      expect(score, equals(0.0));
    });

    test('Zero answers returns 0.0', () {
      final score = PscRules.calculatePscScore(
        correctAnswers: 0,
        incorrectAnswers: 0,
      );
      expect(score, equals(0.0));
    });
  });
}
