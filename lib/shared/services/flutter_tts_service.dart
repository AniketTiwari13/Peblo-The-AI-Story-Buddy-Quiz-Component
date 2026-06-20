import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';
import '../../features/story_buddy/domain/services/tts_service.dart';

/// Concrete TTS implementation using the flutter_tts package.
/// Registered in the DI container via Riverpod.
///
/// NOTE: flutter_tts pause() is known to crash on many Android devices with a
/// StringIndexOutOfBoundsException. This implementation works around that by
/// tracking character offsets, using stop() for pause, and slicing the remaining
/// string when resuming.
class FlutterTtsService implements TtsService {
  FlutterTtsService() : _tts = FlutterTts();

  final FlutterTts _tts;

  void Function()? _onComplete;
  void Function(String)? _onError;
  void Function()? _onStart;
  void Function(int)? _onProgress;

  /// The original full text being spoken.
  String _currentText = '';

  /// Tracks the last absolute character offset spoken.
  int _lastSpokenCharOffset = 0;

  /// Tracks how much of the original string was already spoken before the current segment started.
  int _resumeOffset = 0;

  /// Whether we are in a "paused" state (stopped but pretending to be paused).
  bool _isPaused = false;

  @override
  set onComplete(void Function() callback) => _onComplete = callback;

  @override
  set onError(void Function(String message) callback) => _onError = callback;

  @override
  set onWarning(void Function(String message)? callback) {}

  @override
  set onStart(void Function() callback) => _onStart = callback;

  @override
  set onProgress(void Function(int wordIndex)? callback) => _onProgress = callback;

  @override
  Future<void> initialize() async {
    try {
      await _tts.setLanguage('en-US');
      await _tts.setSpeechRate(0.45);   // slower — child friendly
      await _tts.setPitch(1.1);         // slightly higher — friendly tone
      await _tts.setVolume(1.0);
    } catch (e) {
      debugPrint('[FlutterTts] Error during initialize properties: $e');
    }

    _tts
      ..setStartHandler(() => _onStart?.call())
      ..setCompletionHandler(() {
        if (!_isPaused) {
          _onComplete?.call();
        }
      })
      ..setErrorHandler((msg) => _onError?.call(msg.toString()))
      ..setCancelHandler(() {
        if (!_isPaused) {
          _onComplete?.call();
        }
      })
      ..setProgressHandler((String text, int localStartOffset, int endOffset, String word) {
        // compute the absolute offset in the original full string
        final absoluteOffset = _resumeOffset + localStartOffset;
        _lastSpokenCharOffset = absoluteOffset;
        _onProgress?.call(_computeWordIndex(absoluteOffset));
      });
  }

  /// Computes the word index (0-based) from the absolute character offset in the full text.
  int _computeWordIndex(int charOffset) {
    if (_currentText.isEmpty || charOffset < 0) return 0;

    int wordIndex = 0;
    int i = 0;
    final text = _currentText;
    final len = text.length;

    while (i < len && i <= charOffset) {
      while (i < len && text[i].trim().isEmpty) {
        i++;
      }
      if (i > charOffset) break;
      if (i < len) {
        final wordStartPos = i;
        while (i < len && text[i].trim().isNotEmpty) {
          i++;
        }
        if (charOffset >= wordStartPos && charOffset < i) {
          return wordIndex;
        }
        wordIndex++;
      }
    }
    return wordIndex > 0 ? wordIndex - 1 : 0;
  }

  @override
  Future<void> speak(String text) async {
    _currentText = text;
    _lastSpokenCharOffset = 0;
    _resumeOffset = 0;
    _isPaused = false;
    await _tts.speak(text);
  }

  @override
  Future<void> stop() async {
    _isPaused = false;
    try {
      await _tts.stop();
    } catch (e) {
      debugPrint('[FlutterTts] Ignored stop error: $e');
    }
  }

  @override
  Future<void> pause() async {
    _isPaused = true;
    try {
      // Use stop() instead of pause() to prevent Android native crashes.
      // We rely on substring slicing in resume() to continue playback.
      await _tts.stop();
    } catch (e) {
      debugPrint('[FlutterTts] Ignored pause/stop error: $e');
    }
  }

  @override
  Future<void> resume() async {
    if (_isPaused && _currentText.isNotEmpty) {
      _isPaused = false;
      // Slice the remaining text from the last known offset so it resumes mid-sentence
      if (_lastSpokenCharOffset > 0 && _lastSpokenCharOffset < _currentText.length) {
        _resumeOffset = _lastSpokenCharOffset;
        final remainingText = _currentText.substring(_resumeOffset);
        await _tts.speak(remainingText);
      } else {
        await _tts.speak(_currentText);
      }
    }
  }

  @override
  Future<void> dispose() async {
    _isPaused = false;
    try {
      await _tts.stop();
    } catch (e) {
      debugPrint('[FlutterTts] Ignored dispose error: $e');
    }
  }
}
