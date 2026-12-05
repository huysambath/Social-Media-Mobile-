import 'package:flutter_basic/core/utils/date_time_utils.dart';
import 'package:flutter_basic/core/utils/json_utils.dart';

class FollowUser {
  const FollowUser({
    required this.followId,
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.userName,
    required this.profileImage,
    required this.followedAt,
    required this.isFollowing,
  });

  final int followId;
  final int id;
  final String firstName;
  final String lastName;
  final String userName;
  final String profileImage;
  final DateTime? followedAt;
  final bool isFollowing;

  factory FollowUser.fromJson(Map<String, dynamic> json) {
    return FollowUser(
      followId: readInt(json['follow_id']),
      id: readInt(json['id']),
      firstName: readString(json['first_name']),
      lastName: readString(json['last_name']),
      userName: readString(json['user_name']),
      profileImage: readString(json['profile_image']),
      followedAt: parseServerDate(json['followed_at']),
      isFollowing: readBool(json['is_following']),
    );
  }
}

class FollowList {
  const FollowList({required this.users, required this.total});

  final List<FollowUser> users;
  final int total;

  factory FollowList.fromResponse(dynamic responseData) {
    final response = readMap(responseData);
    final data = readMap(response['data']);
    final userItems = readList(data['users']);

    return FollowList(
      users: [
        for (final item in userItems)
          if (item is Map<String, dynamic>) FollowUser.fromJson(item),
      ],
      total: readInt(data['total'], fallback: readInt(response['total'])),
    );
  }
}
