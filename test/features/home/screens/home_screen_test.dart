import 'package:flutter/material.dart';
import 'package:flutter_basic/features/auth/provider/auth_provider.dart';
import 'package:flutter_basic/features/friends/models/follow_user.dart';
import 'package:flutter_basic/features/friends/providers/follow_provider.dart';
import 'package:flutter_basic/features/posts/providers/post_provider.dart';
import 'package:flutter_basic/features/posts/providers/save_provider.dart';
import 'package:flutter_basic/features/stories/providers/story_provider.dart';
import 'package:flutter_basic/features/friends/providers/suggested_friends_provider.dart';
import 'package:flutter_basic/features/posts/providers/video_playback_provider.dart';
import 'package:flutter_basic/features/home/screens/home_screen.dart';
import 'package:flutter_basic/features/friends/services/follow_service.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

void main() {
  testWidgets('loads follows after the saved user finishes restoring', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(430, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    FlutterSecureStorage.setMockInitialValues({});
    final authProvider = _TestAuthProvider();
    await authProvider.loadSavedUser();
    final followService = _RecordingFollowService();

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<AuthProvider>.value(value: authProvider),
          ChangeNotifierProvider<PostProvider>(
            create: (_) => _EmptyPostProvider(),
          ),
          ChangeNotifierProvider<SaveProvider>(
            create: (_) => _EmptySaveProvider(),
          ),
          ChangeNotifierProvider<StoryProvider>(
            create: (_) => _EmptyStoryProvider(),
          ),
          ChangeNotifierProvider(
            create: (_) => FollowProvider(followService: followService),
          ),
          ChangeNotifierProvider<SuggestedFriendsProvider>(
            create: (_) => _EmptySuggestedFriendsProvider(),
          ),
          ChangeNotifierProvider(create: (_) => VideoPlaybackProvider()),
        ],
        child: const MaterialApp(home: HomeScreen()),
      ),
    );
    await tester.pump();

    expect(followService.loadedUserId, isNull);
    expect(find.text('Settings'), findsNothing);

    authProvider.restoreUser(107);
    await tester.pump();
    await tester.pump();

    expect(followService.loadedUserId, 107);
  });
}

class _TestAuthProvider extends AuthProvider {
  void restoreUser(int id) {
    userId = id;
    notifyListeners();
  }
}

class _RecordingFollowService extends FollowService {
  int? loadedUserId;

  @override
  Future<FollowList> getFollowing(int userId) async {
    loadedUserId = userId;
    return const FollowList(users: [], total: 0);
  }

  @override
  Future<FollowList> getFollowers(int userId) async {
    return const FollowList(users: [], total: 0);
  }
}

class _EmptyPostProvider extends PostProvider {
  @override
  Future<void> loadFeed() async {}
}

class _EmptySaveProvider extends SaveProvider {
  @override
  Future<void> loadSavedPosts() async {}
}

class _EmptyStoryProvider extends StoryProvider {
  @override
  Future<void> loadStories({bool force = false}) async {}
}

class _EmptySuggestedFriendsProvider extends SuggestedFriendsProvider {
  @override
  Future<void> loadFriends(int currentUserId, {bool force = false}) async {}
}
