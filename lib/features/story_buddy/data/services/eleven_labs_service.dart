import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:crypto/crypto.dart';
import 'package:path_provider/path_provider.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

/// Represents a word aligned with its spoken timestamps.
class _WordTiming {
  final String word;
  final double startTime;
  final double endTime;

  _WordTiming(this.word, this.startTime, this.endTime);
}

/// Service that handles the integration with ElevenLabs text-to-speech API.
/// Uses the `/with-timestamps` endpoint to retrieve base64 audio and word alignment data.
class ElevenLabsService {
  ElevenLabsService() : _audioPlayer = AudioPlayer() {
    _audioPlayer.onPlayerComplete.listen((event) {
      _onComplete?.call();
    });
    
    _audioPlayer.onPositionChanged.listen((position) {
      _handlePositionChanged(position);
    });
  }

  final AudioPlayer _audioPlayer;
  
  void Function()? _onComplete;
  // Note: errors are communicated via return value (false from speak()),
  // not via callback, so HybridTtsService can handle fallback logic.
  void Function()? _onStart;
  void Function(int)? _onProgress;

  final List<_WordTiming> _wordTimings = [];
  int _currentWordIndex = -1;

  /// Set callback triggered when narration audio completes playing.
  set onComplete(void Function() callback) => _onComplete = callback;

  /// Error callback is a no-op — errors are communicated via return value.
  set onError(void Function(String message) callback) { /* no-op */ }

  /// Set callback triggered when playback starts.
  set onStart(void Function() callback) => _onStart = callback;

  /// Set callback triggered when a word is spoken (emits word index).
  set onProgress(void Function(int wordIndex)? callback) => _onProgress = callback;

  /// Speaks the given [text] with a voice [voiceId].
  /// Returns true if audio starts playing successfully, else false.
  Future<bool> speak(String text, String voiceId) async {
    const apiKey = String.fromEnvironment('ELEVENLABS_API_KEY');
    if (apiKey.isEmpty) {
      debugPrint('[ElevenLabs] API key is missing. Skipping premium voice.');
      return false;
    }

    try {
      try {
        // Stop any previous playback before starting new one
        await _audioPlayer.stop();
      } catch (e) {
        debugPrint('[ElevenLabs] Ignored stop error before play: $e');
      }
      
      _wordTimings.clear();
      _currentWordIndex = -1;

      // ---- CACHE CHECK ----
      final cacheKey = _generateCacheKey(text, voiceId);
      final cachedData = await _readFromCache(cacheKey);

      if (cachedData != null) {
        debugPrint('[ElevenLabs] Cache HIT for voice: $voiceId, key: $cacheKey');
        _parseAlignment(cachedData.alignment);
        final bytes = cachedData.audioBytes;
        
        debugPrint('[ElevenLabs] Playing cached audio (${bytes.length} bytes) for voice: $voiceId');
        _onStart?.call();
        await _audioPlayer.play(BytesSource(bytes));
        return true;
      }
      // ---- CACHE CHECK END ----

      debugPrint('[ElevenLabs] Cache MISS for voice: $voiceId, key: $cacheKey. Initiating API call.');
      
      final uri = Uri.parse('https://api.elevenlabs.io/v1/text-to-speech/$voiceId/with-timestamps');
      
      final body = json.encode({
        'text': text,
        'model_id': 'eleven_multilingual_v2',
        'voice_settings': {
          'stability': 0.5,
          'similarity_boost': 0.75,
        }
      });

      final response = await http.post(
        uri,
        headers: {
          'xi-api-key': apiKey,
          'Content-Type': 'application/json',
        },
        body: body,
      );
      
      if (response.statusCode != 200) {
        debugPrint('[ElevenLabs] API failed with status code ${response.statusCode}: ${response.body}');
        return false;
      }
      
      final jsonResponse = json.decode(response.body) as Map<String, dynamic>;
      final audioBase64 = jsonResponse['audio_base64'] as String;
      final alignment = jsonResponse['alignment'] as Map<String, dynamic>?;
      
      _parseAlignment(alignment);

      final bytes = base64Decode(audioBase64);

      // ---- CACHE SAVE ----
      // Save asynchronously so playback can start immediately
      _saveToCache(cacheKey, bytes, alignment, {
        'text': text,
        'voiceId': voiceId,
        'modelId': 'eleven_multilingual_v2',
        'createdAt': DateTime.now().toIso8601String(),
      });
      // ---- CACHE SAVE END ----
      
      debugPrint('[ElevenLabs] Playing audio (${bytes.length} bytes) for voice: $voiceId');
      _onStart?.call();
      await _audioPlayer.play(BytesSource(bytes));
      
      return true;
    } catch (e) {
      debugPrint('[ElevenLabs] API call failed: $e');
      // DO NOT call _onError here, just return false so HybridTTS can fallback to local TTS
      return false;
    }
  }

  String _generateCacheKey(String text, String voiceId) {
    final input = '$text|$voiceId|eleven_multilingual_v2';
    final bytes = utf8.encode(input);
    final digest = sha256.convert(bytes);
    return digest.toString();
  }

  Future<_CacheResult?> _readFromCache(String cacheKey) async {
    try {
      final dir = await getApplicationDocumentsDirectory();
      final cacheDir = Directory('${dir.path}/elevenlabs_cache/$cacheKey');
      
      final audioFile = File('${cacheDir.path}/audio.mp3');
      final alignmentFile = File('${cacheDir.path}/alignment.json');
      
      if (await audioFile.exists() && await alignmentFile.exists()) {
        final audioBytes = await audioFile.readAsBytes();
        final alignmentJson = await alignmentFile.readAsString();
        final alignment = json.decode(alignmentJson) as Map<String, dynamic>?;
        
        return _CacheResult(audioBytes, alignment);
      }
    } catch (e) {
      debugPrint('[ElevenLabs] Failed to read from cache: $e');
    }
    return null;
  }

  Future<void> _saveToCache(
    String cacheKey, 
    Uint8List audioBytes, 
    Map<String, dynamic>? alignment, 
    Map<String, dynamic> metadata
  ) async {
    try {
      final dir = await getApplicationDocumentsDirectory();
      final cacheDir = Directory('${dir.path}/elevenlabs_cache/$cacheKey');
      
      if (!await cacheDir.exists()) {
        await cacheDir.create(recursive: true);
      }
      
      final audioFile = File('${cacheDir.path}/audio.mp3');
      await audioFile.writeAsBytes(audioBytes);
      
      final alignmentFile = File('${cacheDir.path}/alignment.json');
      // Save an empty object if null to ensure the file exists and is parsable
      await alignmentFile.writeAsString(json.encode(alignment ?? {}));
      
      final metadataFile = File('${cacheDir.path}/metadata.json');
      await metadataFile.writeAsString(json.encode(metadata));
      
      debugPrint('[ElevenLabs] Saved cache for key: $cacheKey');
    } catch (e) {
      debugPrint('[ElevenLabs] Failed to save to cache: $e');
    }
  }

  void _parseAlignment(Map<String, dynamic>? alignment) {
    _wordTimings.clear();
    _currentWordIndex = -1;
    
    if (alignment == null) return;
    
    final chars = List<String>.from(alignment['characters'] as List);
    final startTimes = List<double>.from(
      (alignment['character_start_times_seconds'] as List).map((e) => (e as num).toDouble()),
    );
    final endTimes = List<double>.from(
      (alignment['character_end_times_seconds'] as List).map((e) => (e as num).toDouble()),
    );

    String currentWord = '';
    double? wordStart;
    double? wordEnd;

    for (var i = 0; i < chars.length; i++) {
      final char = chars[i];
      if (char.trim().isEmpty) {
        if (currentWord.isNotEmpty && wordStart != null && wordEnd != null) {
          _wordTimings.add(_WordTiming(currentWord, wordStart, wordEnd));
          currentWord = '';
          wordStart = null;
          wordEnd = null;
        }
      } else {
        if (currentWord.isEmpty) {
          wordStart = startTimes[i];
        }
        currentWord += char;
        wordEnd = endTimes[i];
      }
    }
    
    // Add the last word if exists
    if (currentWord.isNotEmpty && wordStart != null && wordEnd != null) {
      _wordTimings.add(_WordTiming(currentWord, wordStart, wordEnd));
    }

    debugPrint('[ElevenLabs] Parsed ${_wordTimings.length} word timings');
  }

  /// Handles audio position updates and maps them to word indices.
  ///
  /// Uses a slightly anticipatory approach: the highlight advances to the next
  /// word slightly before its startTime to compensate for UI rendering delay.
  /// This eliminates the visual lag where the highlight trails behind the audio.
  void _handlePositionChanged(Duration position) {
    if (_wordTimings.isEmpty) return;
    
    final currentSeconds = position.inMilliseconds / 1000.0;
    
    // Small anticipation offset (50ms) to compensate for UI rendering delay
    const anticipationOffset = 0.05;
    final adjustedTime = currentSeconds + anticipationOffset;
    
    // Find the word whose time range covers the current position.
    // Walk forward from the current index for efficiency.
    int newIndex = _currentWordIndex;
    
    for (var i = 0; i < _wordTimings.length; i++) {
      final timing = _wordTimings[i];
      if (adjustedTime >= timing.startTime && adjustedTime <= timing.endTime) {
        newIndex = i;
        break;
      }
      // If we've gone past this word's end time, check if we should be on the next word
      if (adjustedTime > timing.endTime && i < _wordTimings.length - 1) {
        final nextTiming = _wordTimings[i + 1];
        if (adjustedTime < nextTiming.startTime) {
          // We're in the gap between two words — show the next word
          // (anticipatory) to avoid lag
          newIndex = i + 1;
          break;
        }
      }
    }
    
    if (newIndex != _currentWordIndex && newIndex >= 0) {
      _currentWordIndex = newIndex;
      _onProgress?.call(newIndex);
    }
  }

  /// Stops current playback.
  Future<void> stop() async {
    try {
      await _audioPlayer.stop();
    } catch (e) {
      debugPrint('[ElevenLabs] Ignored stop error: $e');
    }
    _currentWordIndex = -1;
  }

  /// Pauses current playback.
  Future<void> pause() async {
    try {
      await _audioPlayer.pause();
    } catch (e) {
      debugPrint('[ElevenLabs] Ignored pause error: $e');
    }
  }

  /// Resumes playback.
  Future<void> resume() async {
    try {
      await _audioPlayer.resume();
    } catch (e) {
      debugPrint('[ElevenLabs] Ignored resume error: $e');
    }
  }

  /// Clean up media player resources.
  Future<void> dispose() async {
    try {
      await _audioPlayer.dispose();
    } catch (e) {
      debugPrint('[ElevenLabs] Ignored dispose error: $e');
    }
  }
}

class _CacheResult {
  final Uint8List audioBytes;
  final Map<String, dynamic>? alignment;

  _CacheResult(this.audioBytes, this.alignment);
}
