/// Representation of a selectable voice for story narration.
class VoiceModel {
  const VoiceModel({
    required this.id,
    required this.displayName,
    required this.description,
    required this.isElevenLabs,
    this.voiceId,
  });

  /// Unique identifier (e.g. 'local_male', 'eleven_bella')
  final String id;

  /// Human-friendly display name (e.g. 'Bella (Sweet)', 'System Default')
  final String displayName;

  /// Brief description of the voice character
  final String description;

  /// Whether this is an ElevenLabs premium voice
  final bool isElevenLabs;

  /// ElevenLabs specific voice ID token
  final String? voiceId;

  /// Default list of available narrator voices.
  /// Voice IDs verified against ElevenLabs API v1/voices endpoint.
  static List<VoiceModel> get defaultVoices => const [
        VoiceModel(
          id: 'system_default',
          displayName: '🤖 System default',
          description: 'Standard device voice',
          isElevenLabs: false,
        ),
        VoiceModel(
          id: 'eleven_george',
          displayName: '📖 George (Storyteller)',
          description: 'Warm, captivating storyteller',
          isElevenLabs: true,
          voiceId: 'JBFqnCBsd6RMkjVDRZzb',
        ),
        VoiceModel(
          id: 'eleven_bella',
          displayName: '🎀 Bella (Warm)',
          description: 'Professional, bright and warm',
          isElevenLabs: true,
          voiceId: 'hpp4J3VqNfWAUOO0d1Us',
        ),
        VoiceModel(
          id: 'eleven_jessica',
          displayName: '🌟 Jessica (Playful)',
          description: 'Playful, bright and cheerful',
          isElevenLabs: true,
          voiceId: 'cgSgspJ2msm6clMCkdW9',
        ),
      ];
}
