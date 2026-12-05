import 'package:flutter_basic/core/constants/api_constants.dart';
import 'package:flutter_basic/core/network/api_client.dart';
import 'package:flutter_basic/core/utils/json_utils.dart';
import 'package:flutter_basic/features/posts/models/save_create_request.dart';
import 'package:flutter_basic/features/posts/models/saved_post.dart';

class SaveService {
  SaveService({ApiClient? client}) {
    _client = client ?? ApiClient();
  }

  late final ApiClient _client;

  // Ger Saved Post
  Future<List<SavedPost>> getSavedPosts() async {
    final response = await _client.dio.get(
      ApiConstants.savesPath,
      options: await _client.authOptions(),
    );

    final responseBody = readMap(response.data);
    final data = readMap(responseBody['data']);
    final posts = readList(data['posts']);

    return [
      for (final post in posts)
        if (post is Map<String, dynamic>) SavedPost.fromJson(post),
    ];
  }

  // Save Post
  Future<int> savePost(int postId) async {
    final response = await _client.dio.post(
      ApiConstants.createSavePath,
      data: SaveCreateRequest(postId: postId).toJson(),
      options: await _client.authOptions(),
    );

    final responseBody = readMap(response.data);
    final data = readMap(responseBody['data']);

    return readInt(data['id']);
  }

  // Remove Save Post
  Future<void> removeSavedPost(int postId) async {
    await _client.dio.delete(
      ApiConstants.deleteSavePath(postId),
      options: await _client.authOptions(),
    );
  }
}
