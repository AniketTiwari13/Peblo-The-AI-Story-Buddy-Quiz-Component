import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:vibration/vibration.dart';

/// Centralized service for all haptic and vibration feedback.
/// Uses the [vibration] package to provide customized feedback patterns,
/// with graceful fallback to system haptics or skipping if unsupported.
class HapticService {
  HapticService._();

  static bool? _hasVibrator;
  static bool? _hasCustomVibrationsSupport;

  /// Initializes the service by checking hardware capabilities.
  static Future<void> initialize() async {
    if (kIsWeb) {
      _hasVibrator = false;
      return;
    }
    
    try {
      _hasVibrator = await Vibration.hasVibrator();
      _hasCustomVibrationsSupport = await Vibration.hasCustomVibrationsSupport();
    } catch (e) {
      debugPrint('[HapticService] Initialization failed: $e');
      _hasVibrator = false;
    }
  }

  /// Triggers a strong error vibration.
  /// Used for wrong answers and invalid actions.
  static Future<void> error() async {
    if (_hasVibrator == true) {
      if (_hasCustomVibrationsSupport == true) {
        await Vibration.vibrate(duration: 500, amplitude: 255);
      } else {
        await Vibration.vibrate(duration: 500);
      }
    } else {
      // Fallback if vibration package fails or returns false
      HapticFeedback.heavyImpact();
    }
  }

  /// Triggers a rhythmic celebration vibration pattern.
  /// Used when confetti starts or story completes successfully.
  static Future<void> celebration() async {
    if (_hasVibrator == true && _hasCustomVibrationsSupport == true) {
      // Pattern: wait, vibrate, wait, vibrate
      await Vibration.vibrate(
        pattern: [0, 150, 100, 150, 100, 300],
        intensities: [0, 128, 0, 128, 0, 255],
      );
    } else if (_hasVibrator == true) {
      await Vibration.vibrate(pattern: [0, 150, 100, 150, 100, 300]);
    } else {
      HapticFeedback.mediumImpact();
    }
  }

  /// Light haptic feedback for UI interactions (buttons, selections).
  static Future<void> selection() async {
    if (_hasVibrator == true) {
      if (_hasCustomVibrationsSupport == true) {
        await Vibration.vibrate(duration: 50, amplitude: 64);
      } else {
        await Vibration.vibrate(duration: 50);
      }
    } else {
      HapticFeedback.selectionClick();
    }
  }
}
