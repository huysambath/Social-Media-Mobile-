import 'package:flutter_basic/core/constants/api_constants.dart';
import 'package:flutter_basic/core/network/api_client.dart';
import 'package:flutter_basic/features/friends/models/follow_create_request.dart';
import 'package:flutter_basic/features/friends/models/follow_user.dart';

class FollowService {
  FollowService({ApiClient? client}) {
    _client = client ?? ApiClient();
  }

  late final ApiClient _client;

  Future<FollowList> getFollowers(int userId) async {
    final response = await _client.dio.get(
      ApiConstants.followersPath(userId),
      queryParameters: {'page': 1, 'per_page': 1000},
      options: await _client.authOptions(),
    );

    return FollowList.fromResponse(response.data);
  }

  Future<FollowList> getFollowing(int userId) async {
    final response = await _client.dio.get(
      ApiConstants.followingPath(userId),
      queryParameters: {'page': 1, 'per_page': 1000},
      options: await _client.authOptions(),
    );

    return FollowList.fromResponse(response.data);
  }

  Future<void> followUser(int userId) async {
    final request = FollowCreateRequest(followingId: userId);

    await _client.dio.post(
      ApiConstants.createFollowPath,
      data: request.toJson(),
      options: await _client.authOptions(),
    );
  }

  Future<void> unfollowUser(int userId) async {
    await _client.dio.delete(
      ApiConstants.deleteFollowPath(userId),
      options: await _client.authOptions(),
    );
  }
}
