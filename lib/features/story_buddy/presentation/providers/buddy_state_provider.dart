import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../states/buddy_state.dart';

part 'buddy_state_provider.g.dart';

/// Manages the AI buddy character's visual state.
/// Observed by [AiBuddyWidget] to drive animations.
@riverpod
class BuddyStateNotifier extends _$BuddyStateNotifier {
  @override
  BuddyState build() => BuddyState.idle;

  void setState(BuddyState newState) {
    state = newState;
  }
}

/// Convenience short alias used by other providers.
final buddyStateProvider = buddyStateNotifierProvider;
