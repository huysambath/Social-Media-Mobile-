import 'package:flutter_basic/core/constants/api_constants.dart';
import 'package:flutter_basic/core/network/api_client.dart';
import 'package:flutter_basic/features/friends/models/suggested_friend.dart';

class SuggestedFriendsService {
  SuggestedFriendsService({ApiClient? client}) {
    _client = client ?? ApiClient();
  }

  late final ApiClient _client;

  Future<SuggestedFriendList> getUsers({String? search}) async {
    final response = await _client.dio.get(
      ApiConstants.usersPath,
      queryParameters: {
        'page': 1,
        'per_page': 100,
        if (search != null && search.trim().isNotEmpty) 'q': search.trim(),
      },
      options: await _client.authOptions(),
    );

    return SuggestedFriendList.fromResponse(response.data);
  }
}
