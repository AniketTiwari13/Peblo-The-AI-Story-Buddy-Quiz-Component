import 'package:freezed_annotation/freezed_annotation.dart';

part 'story_model.freezed.dart';

/// Data model for the story content.
@freezed
abstract class StoryModel with _$StoryModel {
  const factory StoryModel({
    required String title,
    required String content,
    @Default('en-US') String language,
  }) = _StoryModel;

  const StoryModel._();

  /// The default story for this assignment.
  static StoryModel get defaultStory => const StoryModel(
        title: 'The Adventure of Pip',
        content:
            'Once upon a time, a clever little robot named Pip lost his shiny '
            'blue gear in the Whispering Woods. He searched high and low, '
            'asking the talking trees and friendly fireflies for help. Finally, '
            'a wise old owl spotted the gear glimmering near the moonlit stream. '
            '"Your gear is where the water sings!" hooted the owl. Pip rushed '
            'over, found his precious gear, and danced all the way home under '
            'the stars!',
      );
}
