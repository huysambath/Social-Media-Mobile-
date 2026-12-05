import 'dart:async';

import 'package:flutter_basic/features/friends/models/follow_user.dart';
import 'package:flutter_basic/features/friends/providers/follow_provider.dart';
import 'package:flutter_basic/features/friends/services/follow_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('loads persisted follows and toggles users', () async {
    final service = _FakeFollowService();
    final provider = FollowProvider(followService: service);
    addTearDown(provider.dispose);

    await provider.loadFollows(92);

    expect(provider.followerCount, 3);
    expect(provider.followingCount, 1);
    expect(provider.isFollowing(9), isTrue);

    expect(await provider.toggleFollow(9), isTrue);
    expect(service.unfollowedUserId, 9);
    expect(provider.isFollowing(9), isFalse);
    expect(provider.followingCount, 0);

    expect(await provider.toggleFollow(20), isTrue);
    expect(service.followedUserId, 20);
    expect(provider.isFollowing(20), isTrue);
    expect(provider.followingCount, 1);
  });

  test('recovers when the follow request fails', () async {
    final provider = FollowProvider(
      followService: _FakeFollowService(shouldFail: true),
    );
    addTearDown(provider.dispose);

    expect(await provider.toggleFollow(20), isFalse);
    expect(provider.isFollowing(20), isFalse);
    expect(provider.isUpdating(20), isFalse);
    expect(provider.errorMessage, isNotNull);
  });

  test('keeps following list when followers request fails', () async {
    final provider = FollowProvider(
      followService: _FakeFollowService(shouldFailFollowers: true),
    );
    addTearDown(provider.dispose);

    await provider.loadFollows(92);

    expect(provider.isFollowing(9), isTrue);
    expect(provider.followingCount, 1);
    expect(provider.errorMessage, isNotNull);
  });

  test('old refresh does not overwrite a new follow', () async {
    final service = _DelayedFollowService();
    final provider = FollowProvider(followService: service);
    addTearDown(provider.dispose);

    final refresh = provider.loadFollows(92);
    await provider.toggleFollow(20);
    service.followingResult.complete(const FollowList(users: [], total: 0));
    await refresh;

    expect(provider.isFollowing(20), isTrue);
    expect(provider.followingCount, 1);
  });
}

class _FakeFollowService extends FollowService {
  _FakeFollowService({
    this.shouldFail = false,
    this.shouldFailFollowers = false,
  });

  final bool shouldFail;
  final bool shouldFailFollowers;
  int? followedUserId;
  int? unfollowedUserId;

  @override
  Future<FollowList> getFollowers(int userId) async {
    if (shouldFailFollowers) throw Exception('Followers failed');
    return const FollowList(users: [], total: 3);
  }

  @override
  Future<FollowList> getFollowing(int userId) async {
    return const FollowList(
      users: [
        FollowUser(
          followId: 1,
          id: 9,
          firstName: 'Visal',
          lastName: 'Bang',
          userName: 'bath',
          profileImage: '',
          followedAt: null,
          isFollowing: true,
        ),
      ],
      total: 1,
    );
  }

  @override
  Future<void> followUser(int userId) async {
    if (shouldFail) throw Exception('Follow failed');
    followedUserId = userId;
  }

  @override
  Future<void> unfollowUser(int userId) async {
    if (shouldFail) throw Exception('Unfollow failed');
    unfollowedUserId = userId;
  }
}

class _DelayedFollowService extends _FakeFollowService {
  final Completer<FollowList> followingResult = Completer<FollowList>();

  @override
  Future<FollowList> getFollowing(int userId) {
    return followingResult.future;
  }
}
