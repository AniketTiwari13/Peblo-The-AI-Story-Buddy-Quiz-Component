import '../../data/models/quiz_model.dart';
import '../../data/models/story_model.dart';
import '../services/quiz_factory.dart';

/// Local data source that simulates what a backend would provide.
/// Swap this with a RemoteDataSource later without changing any other layer.
class StoryLocalDatasource {
  const StoryLocalDatasource();

  /// Returns the story content.
  Future<StoryModel> fetchStory() async {
    // Simulate a small network delay for realism
    await Future<void>.delayed(const Duration(milliseconds: 300));
    return StoryModel.defaultStory;
  }

  /// Returns a dynamic quiz based on the story content.
  /// This mirrors what a real backend or LLM service would return.
  Future<QuizModel> fetchQuiz() async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    final story = await fetchStory();
    return QuizFactory.generateQuiz(story);
  }
}
