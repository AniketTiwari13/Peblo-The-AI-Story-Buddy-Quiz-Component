import 'dart:async';

/// Simple debouncer to prevent rapid successive calls.
/// Use for button taps to avoid multiple TTS triggers.
class Debouncer {
  Debouncer({required this.delay});

  final Duration delay;
  Timer? _timer;

  bool get isActive => _timer?.isActive ?? false;

  /// Runs [action] after [delay] elapses without another call.
  void run(void Function() action) {
    _timer?.cancel();
    _timer = Timer(delay, action);
  }

  /// Cancels any pending action.
  void cancel() {
    _timer?.cancel();
  }

  /// Disposes the debouncer and cancels pending timers.
  void dispose() {
    _timer?.cancel();
    _timer = null;
  }
}
