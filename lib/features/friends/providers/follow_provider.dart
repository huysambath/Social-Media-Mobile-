import 'package:flutter/foundation.dart';
import 'package:flutter_basic/features/friends/services/follow_service.dart';

class FollowProvider extends ChangeNotifier {
  FollowProvider({FollowService? followService}) {
    service = followService ?? FollowService();
  }

  late final FollowService service;

  final Set<int> followingIds = {};
  final Set<int> followerIds = {};
  final Set<int> updatingUserIds = {};

  int _followChangeVersion = 0;

  int followerCount = 0;
  int followingCount = 0;
  bool isLoading = false;
  String? errorMessage;

  bool isFollowing(int userId) {
    return followingIds.contains(userId);
  }

  /// True when [userId] already follows the current user, so the UI can
  /// offer "Follow back" instead of a plain "Follow".
  bool followsMe(int userId) {
    return followerIds.contains(userId);
  }

  bool isUpdating(int userId) {
    return updatingUserIds.contains(userId);
  }

  Future<void> loadFollows(int currentUserId) async {
    if (isLoading) return;

    isLoading = true;
    errorMessage = null;
    final versionAtStart = _followChangeVersion;
    notifyListeners();

    try {
      final following = await service.getFollowing(currentUserId);

      if (_followChangeVersion == versionAtStart) {
        followingIds
          ..clear()
          ..addAll(following.users.map((user) => user.id));
        followingCount = following.total;
      }
    } catch (error) {
      errorMessage = error.toString();
    }

    try {
      final followers = await service.getFollowers(currentUserId);

      if (_followChangeVersion == versionAtStart) {
        followerIds
          ..clear()
          ..addAll(followers.users.map((user) => user.id));
      }
      followerCount = followers.total;
    } catch (error) {
      errorMessage ??= error.toString();
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> toggleFollow(int userId) async {
    if (updatingUserIds.contains(userId)) return false;

    final wasFollowing = isFollowing(userId);
    updatingUserIds.add(userId);
    errorMessage = null;
    notifyListeners();

    try {
      if (wasFollowing) {
        await service.unfollowUser(userId);
        _followChangeVersion++;
        followingIds.remove(userId);
        if (followingCount > 0) followingCount--;
      } else {
        await service.followUser(userId);
        _followChangeVersion++;
        followingIds.add(userId);
        followingCount++;
      }
      return true;
    } catch (error) {
      errorMessage = error.toString();
      return false;
    } finally {
      updatingUserIds.remove(userId);
      notifyListeners();
    }
  }

  void clearFollows() {
    _followChangeVersion++;
    followingIds.clear();
    followerIds.clear();
    updatingUserIds.clear();
    followerCount = 0;
    followingCount = 0;
    isLoading = false;
    errorMessage = null;
    notifyListeners();
  }
}
