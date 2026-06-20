import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/constants/app_durations.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../shared/services/hybrid_tts_service.dart';
import '../../domain/services/tts_service.dart';
import '../states/buddy_state.dart';
import '../states/tts_state.dart';
import 'buddy_state_provider.dart';
import 'voice_provider.dart';
import '../../domain/entities/voice_model.dart';

part 'tts_provider.g.dart';

/// Provider for transient TTS warnings (like fallback).
final ttsWarningProvider = StateProvider<String?>((ref) => null);

/// Riverpod provider for the TTS service instance.
@Riverpod(keepAlive: true)
TtsService ttsService(Ref ref) {
  final service = HybridTtsService();

  // Watch selected voice and keep the service updated
  ref.listen(selectedVoiceProvider, (previous, next) {
    service.updateVoice(next);
  });

  // Apply initial selected voice
  final initialVoice = ref.read(selectedVoiceProvider);
  service.updateVoice(initialVoice);

  ref.onDispose(service.dispose);
  return service;
}

/// Manages the TTS lifecycle state with retry logic.
@riverpod
class TtsNotifier extends _$TtsNotifier {
  static const int _maxRetries = 3;
  Completer<void>? _speakCompleter;

  /// The last text we were asked to speak — needed for auto-restart on voice change.
  String _lastText = '';

  @override
  TtsState build() {
    ref.onDispose(_cleanup);

    // Watch for voice changes and auto-restart if we are in an active state
    ref.listen(selectedVoiceProvider, (previous, next) {
      if (previous != null && previous.voiceId != next.voiceId) {
        if (state.isPlaying || state.isPaused || state.isCompleted) {
          if (_lastText.isNotEmpty) {
            restart(_lastText);
          }
        }
      }
    });

    return const TtsState();
  }

  void _cleanup() {
    _cancelCompleter();
  }

  /// Safely cancel any pending completer without throwing.
  void _cancelCompleter() {
    if (_speakCompleter != null && !_speakCompleter!.isCompleted) {
      _speakCompleter!.completeError('cancelled');
    }
    _speakCompleter = null;
  }

  /// Starts the TTS narration from the beginning.
  Future<void> readStory(String text) async {
    if (state.isActive) return; // guard against double-trigger

    _lastText = text;

    state = state.copyWith(
      status: TtsStatus.loading,
      clearError: true,
      clearHighlight: true,
    );

    ref.read(buddyStateProvider.notifier).setState(BuddyState.speaking);

    await _attemptSpeak(text);
  }

  /// Forcefully stops current narration and restarts from the beginning.
  Future<void> restart(String text) async {
    await stop();
    // Tiny delay to ensure resources are freed
    await Future<void>.delayed(const Duration(milliseconds: 100));
    await readStory(text);
  }

  Future<void> _attemptSpeak(String text) async {
    try {
      final service = ref.read(ttsServiceProvider);

      // Cancel any existing completer before creating a new one
      _cancelCompleter();
      _speakCompleter = Completer<void>();

      service
        ..onStart = () {
          if (state.isLoading || state.isPaused) {
            state = state.copyWith(status: TtsStatus.playing);
          }
        }
        ..onProgress = (int wordIndex) {
          if (state.isPlaying) {
            state = state.copyWith(highlightedWordIndex: wordIndex);
          }
        }
        ..onComplete = () {
          if (_speakCompleter != null && !_speakCompleter!.isCompleted) {
            _speakCompleter!.complete();
          }
        }
        ..onError = (msg) {
          if (_speakCompleter != null && !_speakCompleter!.isCompleted) {
            _speakCompleter!.completeError(msg);
          }
        }
        ..onWarning = (msg) {
          // Send warning message via a separate provider so UI can show a transient Snackbar
          ref.read(ttsWarningProvider.notifier).state = msg;
          
          // Fallback activated: sync the UI so it accurately reflects that we are now using System Default
          ref.read(selectedVoiceProvider.notifier).selectVoice(VoiceModel.defaultVoices.first);
        };

      await service.initialize();
      await service.speak(text);

      // Wait for completion or timeout
      await _speakCompleter!.future.timeout(
        const Duration(minutes: 3),
        onTimeout: () {
          throw TimeoutException('TTS timed out', const Duration(minutes: 3));
        },
      );

      state = state.copyWith(
        status: TtsStatus.completed,
        clearError: true,
        clearHighlight: true,
      );
      ref.read(buddyStateProvider.notifier).setState(BuddyState.idle);
    } catch (e, st) {
      // Don't retry if we were cancelled (e.g. by pause or stop)
      if (e.toString() == 'cancelled') {
        debugPrint('[TtsNotifier] Speak was cancelled (likely pause/stop)');
        return;
      }
      await _handleError(text, e, st);
    }
  }

  Future<void> _handleError(String text, Object error, StackTrace stackTrace) async {
    debugPrint('[TtsNotifier] Exception caught during speak: $error');
    debugPrint('[TtsNotifier] Stack trace: $stackTrace');
    if (state.retryCount < _maxRetries) {
      // Exponential backoff: 1s, 2s, 4s
      final delay = AppDurations.ttsRetryBase * (1 << state.retryCount);
      state = state.copyWith(
        status: TtsStatus.failed,
        errorMessage: AppStrings.ttsTakingTooLong,
        retryCount: state.retryCount + 1,
      );

      await Future<void>.delayed(delay);

      if (state.isFailed) {
        // Still failed after delay — attempt retry
        await _attemptSpeak(text);
      }
    } else {
      state = state.copyWith(
        status: TtsStatus.failed,
        errorMessage: AppStrings.ttsMaxRetriesReached,
      );
      ref.read(buddyStateProvider.notifier).setState(BuddyState.sorry);
    }
  }

  /// Stops the current narration completely.
  Future<void> stop() async {
    _cancelCompleter();
    final service = ref.read(ttsServiceProvider);
    try {
      await service.stop();
    } catch (e) {
      debugPrint('[TtsNotifier] Ignored stop error: $e');
    }
    state = state.copyWith(
      status: TtsStatus.idle,
      clearError: true,
      clearHighlight: true,
    );
    ref.read(buddyStateProvider.notifier).setState(BuddyState.idle);
  }

  /// Pauses the current narration.
  Future<void> pause() async {
    // Cancel the completer so _attemptSpeak doesn't deadlock waiting for it.
    _cancelCompleter();
    final service = ref.read(ttsServiceProvider);
    try {
      await service.pause();
    } catch (e) {
      debugPrint('[TtsNotifier] Ignored pause error: $e');
    }
    state = state.copyWith(status: TtsStatus.paused);
    ref.read(buddyStateProvider.notifier).setState(BuddyState.idle);
  }

  /// Resumes the current narration.
  Future<void> resume() async {
    if (!state.isPaused) return;

    state = state.copyWith(status: TtsStatus.playing);
    ref.read(buddyStateProvider.notifier).setState(BuddyState.speaking);

    final service = ref.read(ttsServiceProvider);

    // Create a fresh completer for the resumed playback
    _speakCompleter = Completer<void>();

    try {
      await service.resume();

      // Wait for completion
      await _speakCompleter!.future.timeout(
        const Duration(minutes: 3),
        onTimeout: () {
          throw TimeoutException('TTS timed out on resume', const Duration(minutes: 3));
        },
      );

      state = state.copyWith(
        status: TtsStatus.completed,
        clearError: true,
        clearHighlight: true,
      );
      ref.read(buddyStateProvider.notifier).setState(BuddyState.idle);
    } catch (e) {
      if (e.toString() == 'cancelled') {
        debugPrint('[TtsNotifier] Resume was cancelled');
        return;
      }
      debugPrint('[TtsNotifier] Resume error: $e');
      // If resume fails, don't retry — just go idle
      state = state.copyWith(
        status: TtsStatus.idle,
        clearError: true,
        clearHighlight: true,
      );
      ref.read(buddyStateProvider.notifier).setState(BuddyState.idle);
    }
  }

  /// Toggles between pause and resume/play.
  Future<void> togglePauseResume(String text) async {
    if (state.isPlaying) {
      await pause();
    } else if (state.isPaused) {
      await resume();
    } else {
      await readStory(text);
    }
  }

  /// Manual retry — resets retry count and attempts again.
  Future<void> retry(String text) async {
    _cancelCompleter();
    state = const TtsState(); // full reset
    await readStory(text);
  }
}
