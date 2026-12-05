import 'package:flutter/material.dart';
import 'package:flutter_basic/features/auth/provider/auth_provider.dart';
import 'package:flutter_basic/features/stories/models/story.dart';
import 'package:flutter_basic/features/stories/screens/story_viewer_screen.dart';
import 'package:flutter_basic/features/stories/providers/story_provider.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_basic/features/stories/widgets/story_reaction_burst.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

void main() {
  testWidgets('active story progress advances with the story timer', (
    tester,
  ) async {
    final authProvider = await _authProviderForUser(99);

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: authProvider),
          ChangeNotifierProvider(create: (_) => StoryProvider()),
        ],
        child: MaterialApp(
          home: StoryViewerScreen(
            stories: [_story(id: 1, userId: 10, userName: 'Story User')],
            initialStoryId: 1,
          ),
        ),
      ),
    );

    final progressFinder = find.byType(LinearProgressIndicator).first;
    expect(progressFinder, findsOneWidget);

    await tester.pump(const Duration(milliseconds: 2500));

    final progress = tester.widget<LinearProgressIndicator>(progressFinder);
    expect(progress.value, closeTo(0.5, 0.05));
  });

  testWidgets('right and left sides navigate between users stories', (
    tester,
  ) async {
    final authProvider = await _authProviderForUser(99);

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: authProvider),
          ChangeNotifierProvider(create: (_) => StoryProvider()),
        ],
        child: MaterialApp(
          home: StoryViewerScreen(
            stories: [
              _story(id: 1, userId: 10, userName: 'First User'),
              _story(id: 2, userId: 11, userName: 'Second User'),
            ],
            initialStoryId: 1,
          ),
        ),
      ),
    );

    expect(find.text('First User'), findsOneWidget);
    expect(find.byType(TextField), findsOneWidget);
    expect(find.text('Write a comment...'), findsOneWidget);
    const reactionLabels = ['Like', 'Love', 'Haha', 'Wow', 'Sad', 'Angry'];
    for (final reaction in reactionLabels) {
      expect(find.byTooltip(reaction), findsOneWidget);
    }

    final reactionCenters = [
      for (final reaction in reactionLabels)
        tester.getCenter(find.byTooltip(reaction)),
    ];
    expect(reactionCenters.map((center) => center.dx).toSet().length, 1);
    expect(
      reactionCenters.map((center) => center.dy),
      orderedEquals(
        reactionCenters.map((center) => center.dy).toList()..sort(),
      ),
    );
    expect(
      reactionCenters.first.dx,
      greaterThan(tester.getSize(find.byType(Scaffold)).width * 0.8),
    );

    await tester.tap(find.byTooltip('Love'));
    await tester.pump();
    expect(find.byType(StoryReactionBurst), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 1100));
    expect(find.byType(StoryReactionBurst), findsNothing);

    final screenSize = tester.getSize(find.byType(Scaffold));
    await tester.tapAt(Offset(screenSize.width * 0.8, screenSize.height * 0.5));
    await tester.pump(const Duration(milliseconds: 250));
    expect(find.text('Second User'), findsOneWidget);

    await tester.tapAt(Offset(screenSize.width * 0.1, screenSize.height * 0.5));
    await tester.pump(const Duration(milliseconds: 250));
    expect(find.text('First User'), findsOneWidget);
  });

  testWidgets('does not show reaction choices on the current user story', (
    tester,
  ) async {
    final authProvider = await _authProviderForUser(10);

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: authProvider),
          ChangeNotifierProvider(create: (_) => StoryProvider()),
        ],
        child: MaterialApp(
          home: StoryViewerScreen(
            stories: [_story(id: 1, userId: 10, userName: 'My Story')],
            initialStoryId: 1,
          ),
        ),
      ),
    );

    expect(find.byIcon(LucideIcons.eye), findsOneWidget);
    expect(find.byIcon(LucideIcons.heart), findsOneWidget);
    expect(find.byType(TextField), findsNothing);
    for (final reaction in ['Like', 'Love', 'Haha', 'Wow', 'Sad', 'Angry']) {
      expect(find.byTooltip(reaction), findsNothing);
    }
  });
}

Future<AuthProvider> _authProviderForUser(int userId) async {
  FlutterSecureStorage.setMockInitialValues({'user_id': '$userId'});
  final authProvider = AuthProvider();
  await authProvider.loadSavedUser();
  return authProvider;
}

Story _story({required int id, required int userId, required String userName}) {
  return Story(
    id: id,
    userId: userId,
    userName: userName,
    mediaUrl: '',
    mediaType: 'image',
    reactCount: 0,
    commentCount: 0,
    viewCount: 0,
  );
}
