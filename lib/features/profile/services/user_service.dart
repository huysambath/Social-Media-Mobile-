import 'package:flutter_basic/core/constants/api_constants.dart';
import 'package:flutter_basic/core/network/api_client.dart';
import 'package:flutter_basic/core/utils/json_utils.dart';
import 'package:flutter_basic/features/auth/models/user_profile.dart';

class UserService {
  UserService({ApiClient? apiClient}) {
    _apiClient = apiClient ?? ApiClient();
  }

  late final ApiClient _apiClient;

  /// Reads one user, used when opening someone else's profile.
  ///
  /// This endpoint answers with `data: {users: [...], total: 1}`, unlike
  /// `/users/me` which answers with the user on its own, so the single user
  /// is lifted out before it is read.
  Future<UserProfile> fetchUser(int userId) async {
    final response = await _apiClient.dio.get(
      '${ApiConstants.usersPath}$userId',
      options: await _apiClient.authOptions(),
    );

    final body = readMap(response.data);
    final data = readChildMapOrSelf(body, 'data');
    final users = readList(data['users']);

    if (users.isEmpty) return UserProfile.fromJson(body);

    return UserProfile.fromJson({'data': readMap(users.first)});
  }
}
