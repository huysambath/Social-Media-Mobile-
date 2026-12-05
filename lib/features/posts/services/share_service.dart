import 'package:flutter_basic/core/constants/api_constants.dart';
import 'package:flutter_basic/core/network/api_client.dart';
import 'package:flutter_basic/core/models/like_create_request.dart';
import 'package:flutter_basic/core/utils/date_time_utils.dart';
import 'package:flutter_basic/core/utils/json_utils.dart';
import 'package:flutter_basic/features/posts/models/post_share.dart';
import 'package:flutter_basic/features/posts/models/share_create_request.dart';

class ShareService {
  ShareService({ApiClient? client}) {
    _client = client ?? ApiClient();
  }

  late final ApiClient _client;

  Future<List<PostShare>> fetchShares({int page = 1, int perPage = 30}) async {
    final response = await _client.dio.get(
      ApiConstants.sharesPath,
      queryParameters: {'page': page, 'per_page': perPage},
      options: await _client.authOptions(),
    );

    final shares = _parseShares(response.data);
    shares.sort(_newestShareFirst);

    return shares;
  }

  Future<PostShare> createShare(int postId, ShareCreateRequest request) async {
    final response = await _client.dio.post(
      ApiConstants.sharePostPath(postId),
      data: request.toJson(),
      options: await _client.authOptions(),
    );

    final payload = readMap(response.data);
    final data = readMap(payload['data']);

    return PostShare.fromJson(data);
  }

  Future<void> updateShare(int shareId, ShareCreateRequest request) async {
    await _client.dio.put(
      ApiConstants.updateSharePath(shareId),
      data: request.toJson(),
      options: await _client.authOptions(),
    );
  }

  // A share carries its own reaction, so it is liked as a 'share' target
  // rather than through the post it points at.
  Future<void> likeShare(int shareId, {String reactionType = 'love'}) async {
    await _client.dio.post(
      ApiConstants.likesPath,
      data: LikeCreateRequest(
        targetId: shareId,
        targetType: 'share',
        reactionType: reactionType,
      ).toJson(),
      options: await _client.authOptions(),
    );
  }

  Future<void> unlikeShare(int shareId) async {
    await _client.dio.delete(
      ApiConstants.likeTargetPath('share', shareId),
      options: await _client.authOptions(),
    );
  }

  // Removes one share. The backend only deletes it when it belongs to the
  // logged in user, so there is nothing extra to check here.
  Future<void> deleteShare(int shareId) async {
    await _client.dio.delete(
      ApiConstants.deleteSharePath(shareId),
      options: await _client.authOptions(),
    );
  }

  List<PostShare> _parseShares(dynamic responseData) {
    final payload = readMap(responseData);
    final items = _findShareList(payload);

    return [
      for (final item in items)
        if (item is Map<String, dynamic>) PostShare.fromJson(item),
    ];
  }

  List<dynamic> _findShareList(Map<String, dynamic> payload) {
    final data = payload['data'];
    if (data is List) return data;

    final dataMap = readMap(data);
    if (dataMap.containsKey('shares')) {
      return readList(dataMap['shares']);
    }

    return readList(payload['shares']);
  }

  int _newestShareFirst(PostShare first, PostShare second) {
    return compareNewestFirst(
      firstDate: first.createdAt,
      secondDate: second.createdAt,
      firstId: first.id,
      secondId: second.id,
    );
  }
}
