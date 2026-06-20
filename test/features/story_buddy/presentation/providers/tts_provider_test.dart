import 'package:flutter_test/flutter_test.dart';
import 'package:ai_story_buddy/features/story_buddy/presentation/states/tts_state.dart';

void main() {
  group('TtsState', () {
    test('initial state is idle', () {
      const state = TtsState();
      expect(state.status, equals(TtsStatus.idle));
      expect(state.isIdle, isTrue);
      expect(state.isLoading, isFalse);
      expect(state.isPlaying, isFalse);
      expect(state.isFailed, isFalse);
      expect(state.retryCount, equals(0));
    });

    test('isActive is true when loading', () {
      const state = TtsState(status: TtsStatus.loading);
      expect(state.isActive, isTrue);
    });

    test('isActive is true when playing', () {
      const state = TtsState(status: TtsStatus.playing);
      expect(state.isActive, isTrue);
    });

    test('isActive is false when idle', () {
      const state = TtsState();
      expect(state.isActive, isFalse);
    });

    test('canRetry is true under 3 retries', () {
      const state = TtsState(status: TtsStatus.failed, retryCount: 2);
      expect(state.canRetry, isTrue);
    });

    test('canRetry is false at 3 retries', () {
      const state = TtsState(status: TtsStatus.failed, retryCount: 3);
      expect(state.canRetry, isFalse);
    });

    test('copyWith updates status correctly', () {
      const initial = TtsState();
      final updated = initial.copyWith(status: TtsStatus.loading);
      expect(updated.status, equals(TtsStatus.loading));
      expect(updated.retryCount, equals(0));
    });

    test('copyWith clearError removes error message', () {
      const state = TtsState(
        status: TtsStatus.failed,
        errorMessage: 'Some error',
      );
      final cleared = state.copyWith(
        status: TtsStatus.idle,
        clearError: true,
      );
      expect(cleared.errorMessage, isNull);
    });

    test('copyWith preserves errorMessage when not clearing', () {
      const state = TtsState(
        status: TtsStatus.failed,
        errorMessage: 'Some error',
      );
      final updated = state.copyWith(retryCount: 1);
      expect(updated.errorMessage, equals('Some error'));
    });
  });
}
