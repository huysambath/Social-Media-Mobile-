import 'package:flutter/material.dart';
import 'package:flutter_basic/features/auth/provider/auth_provider.dart';
import 'package:flutter_basic/features/posts/models/post.dart';
import 'package:flutter_basic/features/friends/providers/follow_provider.dart';
import 'package:flutter_basic/features/posts/providers/post_provider.dart';
import 'package:flutter_basic/features/posts/services/post_service.dart';
import 'package:flutter_basic/features/posts/widgets/post_header.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

void main() {
  testWidgets('follow toggles beside username and options stay right', (
    tester,
  ) async {
    FlutterSecureStorage.setMockInitialValues({'user_id': '99'});
    final authProvider = AuthProvider();
    await authProvider.loadSavedUser();
    final followProvider = _FakeFollowProvider();
    addTearDown(followProvider.dispose);

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: authProvider),
          ChangeNotifierProvider<FollowProvider>.value(value: followProvider),
        ],
        child: const MaterialApp(
          home: Scaffold(body: PostHeader(post: _ownedPost)),
        ),
      ),
    );

    final nameRect = tester.getRect(find.text('Kong Dymond'));
    final followFinder = find.byType(TextButton);
    final moreFinder = find.byTooltip('Post options');
    final followRect = tester.getRect(followFinder);
    final moreRect = tester.getRect(moreFinder);
    final timeRect = tester.getRect(find.text('Recently'));

    expect(followRect.top - nameRect.top, inInclusiveRange(1, 4));
    expect((followRect.center.dy - moreRect.center.dy).abs(), lessThan(7));
    expect((timeRect.left - nameRect.left).abs(), lessThan(1));
    expect(timeRect.top - nameRect.bottom, inInclusiveRange(0, 3));
    expect(followRect.left, greaterThan(nameRect.right));
    expect(moreRect.left, greaterThan(followRect.right));

    final followButton = tester.widget<TextButton>(followFinder);
    expect(followButton.style?.side?.resolve(<WidgetState>{}), isNull);
    final label = tester.widget<Text>(find.text('Follow'));
    expect(label.style?.fontWeight, FontWeight.w700);
    expect(label.style?.fontSize, 13);

    await tester.tap(followFinder);
    await tester.pump();
    expect(find.text('Following'), findsOneWidget);
    expect(find.text('Follow'), findsNothing);

    await tester.tap(followFinder);
    await tester.pump();
    expect(find.text('Follow'), findsOneWidget);
  });

  testWidgets('owner can delete a post from the more menu', (tester) async {
    FlutterSecureStorage.setMockInitialValues({
      'user_id': '2',
      'user_name': 'dymond',
    });
    final authProvider = AuthProvider();
    await authProvider.loadSavedUser();

    final service = _DeletePostService();
    final postProvider = PostProvider(postService: service);
    await postProvider.loadPosts();
    addTearDown(postProvider.dispose);

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: authProvider),
          ChangeNotifierProvider.value(value: postProvider),
        ],
        child: const MaterialApp(
          home: Scaffold(body: PostHeader(post: _ownedPost)),
        ),
      ),
    );

    expect(find.widgetWithText(TextButton, 'Follow'), findsNothing);

    final moreFinder = find.byTooltip('Post options');
    await tester.tap(moreFinder);
    await tester.pumpAndSettle();
    expect(find.text('Delete post'), findsOneWidget);
    expect(find.text('Permanently remove this post'), findsNothing);

    final moreButtonRect = tester.getRect(moreFinder);
    final deleteOptionRect = tester.getRect(find.text('Delete post'));
    expect((deleteOptionRect.right - moreButtonRect.right).abs(), lessThan(24));

    await tester.tap(find.text('Delete post'));
    await tester.pumpAndSettle();
    expect(
      find.text('Are you sure you want to remove this post?'),
      findsOneWidget,
    );
    expect(find.text('Remove'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'Remove'));
    await tester.pumpAndSettle();

    expect(service.deletedPostId, 1);
    expect(postProvider.posts, isEmpty);
  });
}

const _ownedPost = Post(
  id: 1,
  userId: 2,
  firstName: 'Kong',
  lastName: 'Dymond',
  userName: 'dymond',
  profileImage: '',
  content: 'My post',
  likeCount: 0,
  commentCount: 0,
  isLiked: false,
  images: [],
);

class _DeletePostService extends PostService {
  int? deletedPostId;

  @override
  Future<List<Post>> fetchPosts({
    int page = 1,
    int perPage = 30,
    String? search,
  }) async {
    return const [_ownedPost];
  }

  @override
  Future<void> deletePost(int postId) async {
    deletedPostId = postId;
  }
}

class _FakeFollowProvider extends FollowProvider {
  @override
  Future<bool> toggleFollow(int userId) async {
    if (followingIds.contains(userId)) {
      followingIds.remove(userId);
    } else {
      followingIds.add(userId);
    }
    notifyListeners();
    return true;
  }
}
