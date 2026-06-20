import 'package:flutter_test/flutter_test.dart';
import 'package:ai_story_buddy/features/story_buddy/data/models/quiz_model.dart';

void main() {
  group('QuizModel', () {
    test('defaultQuiz has correct values', () {
      final quiz = QuizModel.defaultQuiz;
      expect(quiz.question, isNotEmpty);
      expect(quiz.options, hasLength(4));
      expect(quiz.answer, equals('Blue'));
      expect(quiz.options, contains('Blue'));
    });

    test('isValid returns true for complete quiz', () {
      final quiz = QuizModel.defaultQuiz;
      expect(quiz.isValid, isTrue);
    });

    test('isValid returns false for empty question', () {
      const quiz = QuizModel(
        question: '',
        options: ['A', 'B'],
        answer: 'A',
      );
      expect(quiz.isValid, isFalse);
    });

    test('isValid returns false for empty options', () {
      const quiz = QuizModel(
        question: 'Test?',
        options: [],
        answer: 'A',
      );
      expect(quiz.isValid, isFalse);
    });

    test('hasValidAnswer returns true when answer is in options', () {
      final quiz = QuizModel.defaultQuiz;
      expect(quiz.hasValidAnswer, isTrue);
    });

    test('hasValidAnswer returns false when answer not in options', () {
      const quiz = QuizModel(
        question: 'Test?',
        options: ['A', 'B', 'C'],
        answer: 'D',
      );
      expect(quiz.hasValidAnswer, isFalse);
    });

    test('fromJson deserialises correctly', () {
      final json = {
        'question': 'What colour?',
        'options': ['Red', 'Blue', 'Green'],
        'answer': 'Blue',
      };
      final quiz = QuizModel.fromJson(json);
      expect(quiz.question, equals('What colour?'));
      expect(quiz.options, hasLength(3));
      expect(quiz.answer, equals('Blue'));
    });

    test('supports 3 options', () {
      const quiz = QuizModel(
        question: 'Test?',
        options: ['A', 'B', 'C'],
        answer: 'A',
      );
      expect(quiz.options, hasLength(3));
      expect(quiz.isValid, isTrue);
    });

    test('supports 5 options', () {
      const quiz = QuizModel(
        question: 'Test?',
        options: ['A', 'B', 'C', 'D', 'E'],
        answer: 'C',
      );
      expect(quiz.options, hasLength(5));
      expect(quiz.isValid, isTrue);
    });

    test('equality works for identical quizzes', () {
      const quiz1 = QuizModel(
        question: 'Q?',
        options: ['A', 'B'],
        answer: 'A',
      );
      const quiz2 = QuizModel(
        question: 'Q?',
        options: ['A', 'B'],
        answer: 'A',
      );
      expect(quiz1, equals(quiz2));
    });
  });
}
