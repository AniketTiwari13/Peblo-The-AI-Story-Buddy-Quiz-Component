import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/voice_model.dart';

/// Notifier to manage the user's selected narration voice.
class SelectedVoiceNotifier extends StateNotifier<VoiceModel> {
  SelectedVoiceNotifier() : super(VoiceModel.defaultVoices.first);

  /// Change the current voice selection.
  void selectVoice(VoiceModel voice) {
    state = voice;
  }
}

/// Provider to access the selected voice.
final selectedVoiceProvider =
    StateNotifierProvider<SelectedVoiceNotifier, VoiceModel>((ref) {
  return SelectedVoiceNotifier();
});
