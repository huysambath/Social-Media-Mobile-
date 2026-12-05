import 'package:flutter/material.dart';
import 'package:flutter_basic/features/auth/provider/auth_provider.dart';
import 'package:flutter_basic/features/posts/providers/post_provider.dart';
import 'package:flutter_basic/features/friends/providers/follow_provider.dart';
import 'package:flutter_basic/features/posts/providers/save_provider.dart';
import 'package:flutter_basic/features/stories/providers/story_provider.dart';
import 'package:flutter_basic/features/friends/providers/suggested_friends_provider.dart';
import 'package:flutter_basic/features/settings/screens/settings_screen.dart';
import 'package:flutter_basic/features/profile/screens/profile_tab.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

void main() {
  testWidgets('cover camera button stays at the image bottom right', (
    tester,
  ) async {
    FlutterSecureStorage.setMockInitialValues({
      'user_id': '1',
      'bio': 'Building useful things.',
    });
    final authProvider = AuthProvider();
    await authProvider.loadSavedUser();
    final postProvider = PostProvider();
    final saveProvider = SaveProvider();
    final storyProvider = StoryProvider();
    final followProvider = FollowProvider();
    addTearDown(postProvider.dispose);
    addTearDown(saveProvider.dispose);
    addTearDown(storyProvider.dispose);
    addTearDown(followProvider.dispose);

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: authProvider),
          ChangeNotifierProvider.value(value: postProvider),
          ChangeNotifierProvider.value(value: saveProvider),
          ChangeNotifierProvider.value(value: storyProvider),
          ChangeNotifierProvider.value(value: followProvider),
          ChangeNotifierProvider(create: (_) => SuggestedFriendsProvider()),
        ],
        child: const MaterialApp(home: Scaffold(body: ProfileTab())),
      ),
    );

    final background = find.byWidgetPredicate(
      (widget) => widget is ColoredBox && widget.color == Colors.white,
    );
    expect(background, findsWidgets);
    expect(find.text("What's on your mind?"), findsOneWidget);

    final coverFinder = find.byWidgetPredicate(
      (widget) =>
          widget is SizedBox &&
          widget.height == 180 &&
          widget.width == double.infinity,
    );
    final cameraFinder = find.descendant(
      of: find.bySemanticsLabel('Change cover photo'),
      matching: find.byType(InkWell),
    );
    final coverRect = tester.getRect(coverFinder);
    final cameraRect = tester.getRect(cameraFinder);

    expect(coverRect.right - cameraRect.right, 12);
    expect(coverRect.bottom - cameraRect.bottom, 12);
    expect(cameraRect.size, const Size.square(36));
    expect(find.text('Building useful things.'), findsOneWidget);
    final cameraButton = tester.widget<InkWell>(cameraFinder);
    expect(cameraButton.onTap, isNotNull);

    await tester.tap(find.byTooltip('Profile options'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Settings'), findsOneWidget);

    await tester.tap(find.text('Settings'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byType(SettingsScreen), findsOneWidget);
  });
}
