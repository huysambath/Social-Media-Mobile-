import 'package:flutter_basic/core/utils/json_utils.dart';
import 'package:flutter_basic/features/auth/models/user_profile.dart';

class LoginResponse {
  const LoginResponse({required this.token, required this.user});

  final String token;
  final UserProfile user;

  // Converts the backend JSON into a LoginResponse object.
  factory LoginResponse.fromJson(Map<String, dynamic> json) {
    final data = readChildMapOrSelf(json, 'data');
    final auth = readChildMapOrSelf(data, 'auth');

    return LoginResponse(
      token: readString(auth['token']),
      user: UserProfile.fromJson(data),
    );
  }
}
