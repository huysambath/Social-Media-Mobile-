import 'package:flutter/material.dart';
import 'package:flutter_basic/features/auth/provider/auth_provider.dart';
import 'package:flutter_basic/features/posts/models/post.dart';
import 'package:flutter_basic/features/posts/models/post_share.dart';
import 'package:flutter_basic/features/stories/models/story.dart';
import 'package:flutter_basic/features/friends/models/follow_user.dart';
import 'package:flutter_basic/features/friends/providers/follow_provider.dart';
import 'package:flutter_basic/features/posts/providers/post_provider.dart';
import 'package:flutter_basic/features/posts/providers/save_provider.dart';
import 'package:flutter_basic/features/stories/providers/story_provider.dart';
import 'package:flutter_basic/features/posts/services/post_service.dart';
import 'package:flutter_basic/features/friends/services/follow_service.dart';
import 'package:flutter_basic/features/posts/services/share_service.dart';
import 'package:flutter_basic/features/stories/services/story_service.dart';
import 'package:flutter_basic/features/feed/screens/home_tab.dart';
import 'package:flutter_basic/features/posts/widgets/shared_post_card.dart';
import 'package:flutter_basic/features/posts/widgets/post_actions_row.dart';
import 'package:flutter_basic/features/posts/widgets/user_post_card.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

void main() {
  testWidgets('refreshes posts and stories from the home feed', (tester) async {
    FlutterSecureStorage.setMockInitialValues({'user_id': '99'});
    final authProvider = AuthProvider();
    await authProvider.loadSavedUser();
    final postService = _CountingPostService();
    final shareService = _CountingShareService();
    final storyService = _CountingStoryService();
    final followProvider = FollowProvider(followService: _EmptyFollowService());
    addTearDown(followProvider.dispose);

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: authProvider),
          ChangeNotifierProvider(
            create: (_) => PostProvider(
              postService: postService,
              shareService: shareService,
            ),
          ),
          ChangeNotifierProvider(
            create: (_) => StoryProvider(storyService: storyService),
          ),
          ChangeNotifierProvider.value(value: followProvider),
        ],
        child: const MaterialApp(home: Scaffold(body: HomeTab())),
      ),
    );

    final background = find.byWidgetPredicate(
      (widget) => widget is ColoredBox && widget.color == Colors.white,
    );
    expect(background, findsWidgets);

    final refreshIndicator = tester.widget<RefreshIndicator>(
      find.byType(RefreshIndicator),
    );
    await refreshIndicator.onRefresh();
    await tester.pump();

    expect(postService.fetchCount, 1);
    expect(shareService.fetchCount, 1);
    expect(storyService.fetchCount, 1);
  });

  testWidgets('shows a newly created share in the home feed', (tester) async {
    FlutterSecureStorage.setMockInitialValues({
      'user_id': '92',
      'first_name': 'Heng',
      'last_name': 'Yuri',
      'user_name': 'yuri',
    });
    final authProvider = AuthProvider();
    await authProvider.loadSavedUser();
    final postProvider = PostProvider()
      ..shares.add(
        PostShare(
          id: 5,
          postId: 79,
          userId: 92,
          userName: '',
          caption: 'loy mes',
          createdAt: DateTime.utc(2026, 7, 30, 15, 27),
          post: _sharedPost,
        ),
      );
    final storyProvider = StoryProvider();
    final saveProvider = SaveProvider();
    final followProvider = FollowProvider(followService: _EmptyFollowService());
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
        ],
        child: const MaterialApp(home: Scaffold(body: HomeTab())),
      ),
    );

    expect(find.byType(SharedPostCard), findsOneWidget);
    expect(find.text('loy mes'), findsOneWidget);
    expect(find.text('Visal Bang'), findsOneWidget);
    expect(find.byTooltip('Share options'), findsOneWidget);
    expect(find.byTooltip('Post options'), findsNothing);
    expect(find.textContaining('shared a post'), findsNothing);
    final shareTitle = find.text('Heng Yuri');
    final titleRect = tester.getRect(shareTitle);
    final optionsRect = tester.getRect(find.byTooltip('Share options'));
    expect((titleRect.top - optionsRect.top).abs(), lessThan(3));
    expect(
      find.descendant(
        of: find.byType(UserPostCard),
        matching: find.byType(PostActionsRow),
      ),
      findsNothing,
    );
    expect(find.byType(PostActionsRow), findsOneWidget);
  });
}

class _EmptyFollowService extends FollowService {
  @override
  Future<FollowList> getFollowers(int userId) async {
    return const FollowList(users: [], total: 0);
  }

  @override
  Future<FollowList> getFollowing(int userId) async {
    return const FollowList(users: [], total: 0);
  }
}

const _sharedPost = Post(
  id: 79,
  userId: 9,
  firstName: 'Visal',
  lastName: 'Bang',
  userName: 'bath',
  profileImage: '',
  content: '',
  likeCount: 2,
  commentCount: 1,
  shareCount: 1,
  isLiked: false,
  images: [],
);

class _CountingPostService extends PostService {
  int fetchCount = 0;

  @override
  Future<List<Post>> fetchPosts({
    int page = 1,
    int perPage = 30,
    String? search,
  }) async {
    fetchCount++;
    return const [];
  }
}

class _CountingShareService extends ShareService {
  int fetchCount = 0;

  @override
  Future<List<PostShare>> fetchShares({int page = 1, int perPage = 30}) async {
    fetchCount++;
    return const [];
  }
}

class _CountingStoryService extends StoryService {
  int fetchCount = 0;

  @override
  Future<List<Story>> fetchStories() async {
    fetchCount++;
    return const [];
  }
}
