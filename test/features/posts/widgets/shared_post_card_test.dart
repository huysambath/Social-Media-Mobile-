import 'package:flutter/material.dart';
import 'package:flutter_basic/features/auth/provider/auth_provider.dart';
import 'package:flutter_basic/features/friends/models/follow_user.dart';
import 'package:flutter_basic/features/friends/providers/follow_provider.dart';
import 'package:flutter_basic/features/friends/services/follow_service.dart';
import 'package:flutter_basic/features/posts/models/post.dart';
import 'package:flutter_basic/features/posts/models/post_share.dart';
import 'package:flutter_basic/features/posts/providers/post_provider.dart';
import 'package:flutter_basic/features/posts/providers/save_provider.dart';
import 'package:flutter_basic/features/posts/widgets/shared_post_card.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

void main() {
  testWidgets('shows follow beside another user who shared a post', (
    tester,
  ) async {
    FlutterSecureStorage.setMockInitialValues({
      'user_id': '92',
      'first_name': 'Heng',
      'last_name': 'Yuri',
      'user_name': 'yuri',
    });

    final authProvider = AuthProvider();
    await authProvider.loadSavedUser();
    final followService = _FollowService();
    final followProvider = FollowProvider(followService: followService);
    final postProvider = PostProvider();
    final saveProvider = SaveProvider();
    addTearDown(followProvider.dispose);
    addTearDown(postProvider.dispose);
    addTearDown(saveProvider.dispose);

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: authProvider),
          ChangeNotifierProvider.value(value: followProvider),
          ChangeNotifierProvider.value(value: postProvider),
          ChangeNotifierProvider.value(value: saveProvider),
        ],
        child: const MaterialApp(
          home: Scaffold(
            body: SharedPostCard(
              horizontalPadding: 0,
              share: PostShare(
                id: 5,
                postId: 79,
                userId: 14,
                userName: 'Chit Takeo',
                caption: 'Wow',
                createdAt: null,
                post: Post(
                  id: 79,
                  userId: 92,
                  firstName: 'Heng',
                  lastName: 'Yuri',
                  userName: 'yuri',
                  profileImage: '',
                  content: 'Original post',
                  likeCount: 0,
                  commentCount: 0,
                  shareCount: 1,
                  isLiked: false,
                  images: [],
                ),
              ),
            ),
          ),
        ),
      ),
    );

    expect(find.text('Follow'), findsOneWidget);

    await tester.tap(find.text('Follow'));
    await tester.pump();

    expect(followService.followedUserId, 14);
    expect(find.text('Following'), findsOneWidget);
  });
}

class _FollowService extends FollowService {
  int? followedUserId;

  @override
  Future<FollowList> getFollowers(int userId) async {
    return const FollowList(users: [], total: 0);
  }

  @override
  Future<FollowList> getFollowing(int userId) async {
    return const FollowList(users: [], total: 0);
  }

  @override
  Future<void> followUser(int userId) async {
    followedUserId = userId;
  }

  @override
  Future<void> unfollowUser(int userId) async {}
}
