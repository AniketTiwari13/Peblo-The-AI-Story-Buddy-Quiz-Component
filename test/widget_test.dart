import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ai_story_buddy/main.dart';

void main() {
  testWidgets('App renders without crashing', (WidgetTester tester) async {
    // Run the app within a runAsync to avoid the timer exception
    await tester.runAsync(() async {
      await tester.pumpWidget(
        const ProviderScope(child: AiStoryBuddyApp()),
      );
      expect(find.byType(MaterialApp), findsOneWidget);
    });
  });
}
