import 'package:flutter_basic/core/utils/json_utils.dart';

class UserProfile {
  const UserProfile({
    this.userId,
    this.userName,
    this.firstName,
    this.lastName,
    this.bio,
    this.profileImage,
    this.coverUrl,
  });

  final int? userId;
  final String? userName;
  final String? firstName;
  final String? lastName;
  final String? bio;
  final String? profileImage;
  final String? coverUrl;

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    final data = readChildMapOrSelf(json, 'data');
    final user = readChildMapOrSelf(data, 'user');

    return UserProfile(
      userId: readNullableInt(user['id']),
      userName: readNullableString(user['user_name']),
      firstName: readNullableString(user['first_name']),
      lastName: readNullableString(user['last_name']),
      bio: readNullableString(user['bio']),
      profileImage: readNullableString(user['profile_image']),
      coverUrl: readNullableString(user['cover_url']),
    );
  }
}
