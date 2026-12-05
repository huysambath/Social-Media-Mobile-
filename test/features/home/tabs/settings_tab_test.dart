import 'package:flutter/material.dart';
import 'package:flutter_basic/app/routes/app_routes.dart';
import 'package:flutter_basic/features/auth/provider/auth_provider.dart';
import 'package:flutter_basic/features/stories/models/story.dart';
import 'package:flutter_basic/features/posts/providers/post_provider.dart';
import 'package:flutter_basic/features/friends/providers/follow_provider.dart';
import 'package:flutter_basic/features/stories/providers/story_provider.dart';
import 'package:flutter_basic/features/friends/providers/suggested_friends_provider.dart';
import 'package:flutter_basic/features/stories/services/story_service.dart';
import 'package:flutter_basic/features/settings/screens/settings_tab.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

void main() {
  testWidgets('logout clears account-specific story data', (tester) async {
    await tester.binding.setSurfaceSize(const Size(430, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    FlutterSecureStorage.setMockInitialValues({
      'user_id': '10',
      'user_name': 'first-account',
    });
    final authProvider = AuthProvider();
    await authProvider.loadSavedUser();
    final storyProvider = StoryProvider(
      storyService: _StoryServiceWithReaction(),
    );
    await storyProvider.loadStories();
    final followProvider = FollowProvider()..followingIds.add(20);
    addTearDown(followProvider.dispose);

    expect(storyProvider.stories.single.reactionType, 'wow');

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: authProvider),
          ChangeNotifierProvider(create: (_) => PostProvider()),
          ChangeNotifierProvider.value(value: storyProvider),
          ChangeNotifierProvider.value(value: followProvider),
          ChangeNotifierProvider(create: (_) => SuggestedFriendsProvider()),
        ],
        child: MaterialApp(
          home: const Scaffold(body: SettingsTab()),
          routes: {AppRoutes.login: (_) => const Scaffold(body: Text('Login'))},
        ),
      ),
    );

    final background = find.byWidgetPredicate(
      (widget) => widget is ColoredBox && widget.color == Colors.white,
    );
    expect(background, findsWidgets);

    await tester.tap(find.text('Logout'));
    await tester.pumpAndSettle();

    expect(storyProvider.stories, isEmpty);
    expect(followProvider.followingIds, isEmpty);
    expect(authProvider.userId, isNull);
    expect(find.text('Login'), findsOneWidget);
  });
}

class _StoryServiceWithReaction extends StoryService {
  @override
  Future<List<Story>> fetchStories() async {
    return const [
      Story(
        id: 1,
        userId: 20,
        userName: 'Story owner',
        mediaUrl: '/story.jpg',
        mediaType: 'image',
        reactCount: 1,
        isLiked: true,
        reactionType: 'wow',
        commentCount: 0,
        viewCount: 0,
      ),
    ];
  }
}
