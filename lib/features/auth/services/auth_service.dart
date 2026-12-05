import 'package:dio/dio.dart';
import 'package:flutter_basic/core/constants/api_constants.dart';
import 'package:flutter_basic/core/network/api_client.dart';
import 'package:flutter_basic/core/utils/json_utils.dart';
import 'package:flutter_basic/features/auth/models/login_request.dart';
import 'package:flutter_basic/features/auth/models/login_response.dart';
import 'package:flutter_basic/features/auth/models/register_request.dart';
import 'package:flutter_basic/features/auth/models/user_profile.dart';

class AuthService {
  // Shares the app's client, so login gets the same timeouts and the same
  // debug logging as every other call.
  final Dio dio = ApiClient().dio;
  Future<LoginResponse> login(LoginRequest request) async {
    final response = await dio.post(
      ApiConstants.loginPath,
      data: request.toJson(),
    );
    return LoginResponse.fromJson(readMap(response.data));
  }

  Future<UserProfile> register(RegisterRequest request) async {
    final response = await dio.post(
      ApiConstants.registerPath,
      data: request.toJson(),
    );
    return UserProfile.fromJson(readMap(response.data));
  }

  Future<UserProfile> me(String token) async {
    final response = await dio.get(
      ApiConstants.mePath,
      options: Options(headers: {'Authorization': 'Bearer $token'}),
    );
    return UserProfile.fromJson(readMap(response.data));
  }

  Future<void> updateProfile({
    required String token,
    required int userId,
    required String userName,
    required String firstName,
    required String lastName,
    required String bio,
    String? profileImage,
  }) async {
    await dio.put(
      ApiConstants.updateUserPath(userId),
      data: {
        'user_name': userName,
        'first_name': firstName,
        'last_name': lastName,
        'bio': bio,
        'profile_image': profileImage,
      },
      options: Options(headers: {'Authorization': 'Bearer $token'}),
    );
  }

  Future<void> updateCover({
    required String token,
    required int userId,
    required String coverUrl,
  }) async {
    await dio.put(
      ApiConstants.updateUserPath(userId),
      data: {'cover_url': coverUrl},
      options: Options(headers: {'Authorization': 'Bearer $token'}),
    );
  }
}
