import 'dart:math';

import '../models/quiz_model.dart';
import '../models/story_model.dart';

/// A factory that dynamically generates or retrieves a quiz based on the story.
/// This replaces the hardcoded UI logic and ensures every run feels dynamic.
class QuizFactory {
  const QuizFactory._();

  static final _random = Random();

  /// Generates a dynamic quiz for the given story.
  /// Randomly selects a question from a pool and shuffles the options.
  static QuizModel generateQuiz(StoryModel story) {
    // For this assignment, we use a predefined pool for "The Adventure of Pip".
    // In a real app, this might be parsed from story JSON or an LLM service.
    
    final pool = _pipQuestionPool;
    final selectedBlock = pool[_random.nextInt(pool.length)];

    // Copy options so we can shuffle safely without mutating the original constant pool
    final options = List<String>.from(selectedBlock['options'] as List<String>);
    final answer = selectedBlock['answer'] as String;

    // Shuffle options dynamically at runtime
    options.shuffle(_random);

    return QuizModel(
      question: selectedBlock['question'] as String,
      options: options,
      answer: answer,
    );
  }

  /// A pool of varied questions about the default story.
  static const _pipQuestionPool = [
    {
      'question': "What colour was Pip the Robot's lost gear?",
      'options': ['🔴 Red', '🟢 Green', '🔵 Blue', '🟡 Yellow'],
      'answer': '🔵 Blue',
    },
    {
      'question': "Where did Pip lose his shiny gear?",
      'options': ['🌲 Whispering Woods', '🏔️ Snowy Mountains', '🏜️ Dry Desert', '🏖️ Sandy Beach'],
      'answer': '🌲 Whispering Woods',
    },
    {
      'question': "Who helped Pip find his gear near the stream?",
      'options': ['🦊 A clever fox', '🦉 A wise old owl', '🐸 A jumpy frog', '🐻 A sleepy bear'],
      'answer': '🦉 A wise old owl',
    },
    {
      'question': "What did Pip do all the way home?",
      'options': ['😴 Slept', '🏃‍♂️ Ran quickly', '🕺 Danced', '😭 Cried'],
      'answer': '🕺 Danced',
    },
    {
      'question': "Who did Pip ask for help first?",
      'options': ['🦋 Butterflies', '🪲 Friendly fireflies', '🦗 Crickets', '🐝 Busy bees'],
      'answer': '🪲 Friendly fireflies',
    },
  ];
}
