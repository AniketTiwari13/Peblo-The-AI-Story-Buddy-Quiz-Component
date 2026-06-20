import 'dart:async';
import 'package:flutter/foundation.dart';
import '../../features/story_buddy/domain/entities/voice_model.dart';
import '../../features/story_buddy/domain/services/tts_service.dart';
import '../../features/story_buddy/data/services/eleven_labs_service.dart';
import 'flutter_tts_service.dart';

/// Hybrid TTS Service that delegates speech requests either to ElevenLabs API
/// or falls back to system TTS (via FlutterTtsService).
class HybridTtsService implements TtsService {
  HybridTtsService()
      : _localTts = FlutterTtsService(),
        _elevenLabs = ElevenLabsService();

  final FlutterTtsService _localTts;
  final ElevenLabsService _elevenLabs;

  VoiceModel _selectedVoice = VoiceModel.defaultVoices.first;

  /// Tracks which engine is currently active so we only listen to its callbacks.
  bool _usingElevenLabs = false;

  /// Whether the service is currently in a paused state.
  bool _isPaused = false;

  void Function(String)? _onWarning;

  /// Updates the voice configuration.
  void updateVoice(VoiceModel voice) {
    debugPrint('[HybridTTS] Voice updated to: ${voice.displayName} (isElevenLabs=${voice.isElevenLabs}, voiceId=${voice.voiceId})');
    _selectedVoice = voice;
  }

  @override
  set onComplete(void Function() callback) {
    // Route completion to whichever engine is active
    _localTts.onComplete = () {
      if (!_usingElevenLabs) callback();
    };
    _elevenLabs.onComplete = () {
      if (_usingElevenLabs) callback();
    };
  }

  @override
  set onError(void Function(String message) callback) {
    _localTts.onError = callback;
    _elevenLabs.onError = callback;
  }

  @override
  set onWarning(void Function(String message)? callback) {
    _onWarning = callback;
  }

  @override
  set onStart(void Function() callback) {
    // Route start to whichever engine is active
    _localTts.onStart = () {
      if (!_usingElevenLabs) callback();
    };
    _elevenLabs.onStart = () {
      if (_usingElevenLabs) callback();
    };
  }

  @override
  set onProgress(void Function(int wordIndex)? callback) {
    _localTts.onProgress = (idx) {
      if (!_usingElevenLabs) callback?.call(idx);
    };
    _elevenLabs.onProgress = (idx) {
      if (_usingElevenLabs) callback?.call(idx);
    };
  }

  @override
  Future<void> initialize() async {
    await _localTts.initialize();
  }

  @override
  Future<void> speak(String text) async {
    // Stop any previous playback from either engine
    await stop();
    _isPaused = false;

    if (_selectedVoice.isElevenLabs && _selectedVoice.voiceId != null) {
      debugPrint('[HybridTTS] Attempting ElevenLabs with voiceId: ${_selectedVoice.voiceId}');
      _usingElevenLabs = true;
      final success = await _elevenLabs.speak(text, _selectedVoice.voiceId!);
      if (success) {
        debugPrint('[HybridTTS] ElevenLabs playback started successfully');
        return;
      }
      // If ElevenLabs fails, fall back to System TTS
      debugPrint('[HybridTTS] ElevenLabs failed/inactive. Falling back to local TTS...');
      _onWarning?.call("Sorry! this voice is currently not available, please try in a moment.");
    }

    // Default system TTS speech execution
    _usingElevenLabs = false;
    debugPrint('[HybridTTS] Using local Flutter TTS');
    await _localTts.speak(text);
  }

  @override
  Future<void> stop() async {
    _isPaused = false;
    try {
      await _elevenLabs.stop();
    } catch (e) {
      debugPrint('[HybridTTS] Ignored _elevenLabs.stop() error: $e');
    }
    try {
      await _localTts.stop();
    } catch (e) {
      debugPrint('[HybridTTS] Ignored _localTts.stop() error: $e');
    }
  }

  @override
  Future<void> pause() async {
    _isPaused = true;
    try {
      if (_usingElevenLabs) {
        await _elevenLabs.pause();
      } else {
        await _localTts.pause();
      }
    } catch (e) {
      debugPrint('[HybridTTS] Ignored pause error: $e');
    }
  }

  @override
  Future<void> resume() async {
    if (!_isPaused) return;
    _isPaused = false;
    try {
      if (_usingElevenLabs) {
        await _elevenLabs.resume();
      } else {
        await _localTts.resume();
      }
    } catch (e) {
      debugPrint('[HybridTTS] Ignored resume error: $e');
    }
  }

  @override
  Future<void> dispose() async {
    try { await _elevenLabs.dispose(); } catch (_) {}
    try { await _localTts.dispose(); } catch (_) {}
  }
}
