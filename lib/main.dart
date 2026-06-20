import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/services/haptic_service.dart';
import 'core/theme/app_theme.dart';
import 'features/story_buddy/presentation/screens/story_buddy_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await HapticService.initialize();

  // Lock to portrait orientation for best kid UX
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
  ]);

  // Immersive-style status bar
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
    ),
  );

  runApp(
    const ProviderScope(
      child: AiStoryBuddyApp(),
    ),
  );
}

/// Root application widget.
class AiStoryBuddyApp extends StatelessWidget {
  const AiStoryBuddyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'AI Story Buddy',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.theme,
      home: const StoryBuddyScreen(),
    );
  }
}
