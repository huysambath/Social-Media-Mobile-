import 'package:flutter_basic/core/utils/json_utils.dart';
import 'package:flutter_basic/core/utils/user_text_utils.dart';

class SuggestedFriend {
  const SuggestedFriend({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.userName,
    required this.bio,
    required this.profileImage,
  });

  final int id;
  final String firstName;
  final String lastName;
  final String userName;
  final String? bio;
  final String? profileImage;

  String get displayName {
    return buildDisplayName(
      firstName: firstName,
      lastName: lastName,
      userName: userName,
    );
  }

  String get initials {
    return buildInitials(
      firstName: firstName,
      lastName: lastName,
      userName: userName,
    );
  }

  factory SuggestedFriend.fromJson(Map<String, dynamic> json) {
    return SuggestedFriend(
      id: readInt(json['id']),
      firstName: readString(json['first_name']),
      lastName: readString(json['last_name']),
      userName: readString(json['user_name']),
      bio: readNullableString(json['bio']),
      profileImage: readNullableString(json['profile_image']),
    );
  }
}

class SuggestedFriendList {
  const SuggestedFriendList({required this.users, required this.total});

  final List<SuggestedFriend> users;
  final int total;

  factory SuggestedFriendList.fromResponse(dynamic responseData) {
    final response = readMap(responseData);
    final data = readMap(response['data']);
    final userItems = readList(data['users']);

    return SuggestedFriendList(
      users: [
        for (final item in userItems)
          if (item is Map<String, dynamic>) SuggestedFriend.fromJson(item),
      ],
      total: readInt(
        response['total'],
        fallback: readInt(data['total'], fallback: readInt(data['Total'])),
      ),
    );
  }
}
