import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimensions.dart';
import '../../domain/entities/voice_model.dart';
import '../providers/voice_provider.dart';

/// A child-friendly voice selector widget that allows kids
/// to choose who narrates the story.
class VoiceSelector extends ConsumerWidget {
  const VoiceSelector({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedVoice = ref.watch(selectedVoiceProvider);
    final voices = VoiceModel.defaultVoices;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppDimensions.paddingM),
          child: Row(
            children: [
              const Icon(
                Icons.record_voice_over,
                color: AppColors.textOlive,
                size: 20,
              ),
              const SizedBox(width: 8),
              Text(
                'Choose Voice Buddy:',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: AppColors.textOlive,
                      fontSize: 16,
                      fontWeight: FontWeight.w900,
                    ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppDimensions.paddingS),
        SizedBox(
          height: 70,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: AppDimensions.paddingM),
            itemCount: voices.length,
            itemBuilder: (context, index) {
              final voice = voices[index];
              final isSelected = selectedVoice.id == voice.id;

              return GestureDetector(
                onTap: () {
                  ref.read(selectedVoiceProvider.notifier).selectVoice(voice);
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  margin: const EdgeInsets.only(right: 12, bottom: 8),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: isSelected ? AppColors.primaryYellow : Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: isSelected
                          ? AppColors.textOnYellow
                          : AppColors.optionBorderDefault,
                      width: 2,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: isSelected
                            ? AppColors.primaryYellow.withValues(alpha: 0.3)
                            : Colors.black.withValues(alpha: 0.03),
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        voice.displayName,
                        style: TextStyle(
                          color: isSelected ? AppColors.textOnYellow : AppColors.textDark,
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                          shadows: isSelected
                              ? [
                                  const Shadow(
                                    color: Colors.black26,
                                    offset: Offset(0, 1),
                                    blurRadius: 3,
                                  ),
                                ]
                              : null,
                        ),
                      ),
                      Text(
                        voice.description,
                        style: TextStyle(
                          color: isSelected
                              ? AppColors.textOnYellow.withValues(alpha: 0.7)
                              : AppColors.textMedium,
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
