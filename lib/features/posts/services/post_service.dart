import 'package:flutter_basic/core/constants/api_constants.dart';
import 'package:flutter_basic/core/network/api_client.dart';
import 'package:flutter_basic/core/utils/date_time_utils.dart';
import 'package:flutter_basic/core/utils/json_utils.dart';
import 'package:flutter_basic/core/models/like_create_request.dart';
import 'package:flutter_basic/features/posts/models/post.dart';
import 'package:flutter_basic/features/posts/models/post_create_request.dart';
import 'package:flutter_basic/features/posts/models/post_update_request.dart';

class PostService {
  PostService({ApiClient? client}) {
    _client = client ?? ApiClient();
  }

  late final ApiClient _client;

  Future<List<Post>> fetchPosts({
    int page = 1,
    int perPage = 70,
    String? search,
  }) async {
    final response = await _client.dio.get(
      ApiConstants.postsPath,
      queryParameters: {
        'page': page,
        'per_page': perPage,
        if (search != null && search.trim().isNotEmpty) 'q': search.trim(),
      },
      options: await _client.authOptions(),
    );

    final payload = readMap(response.data);
    final data = readMap(payload['data']);
    final posts = readList(data['posts']);

    final postList = <Post>[];
    for (final postJson in posts) {
      if (postJson is Map<String, dynamic>) {
        postList.add(Post.fromJson(postJson));
      }
    }

    postList.sort(_newestPostFirst);
    return postList;
  }

  Future<Post> fetchPost(int postId) async {
    final response = await _client.dio.get(
      ApiConstants.postByIdPath(postId),
      options: await _client.authOptions(),
    );

    final payload = readMap(response.data);
    return Post.fromJson(readMap(payload['data']));
  }

  Future<void> createPost(PostCreateRequest request) async {
    await _client.dio.post(
      ApiConstants.createPostPath,
      data: request.toJson(),
      options: await _client.authOptions(),
    );
  }

  Future<void> updatePost(int postId, PostUpdateRequest request) async {
    await _client.dio.put(
      ApiConstants.updatePostPath(postId),
      data: request.toJson(),
      options: await _client.authOptions(),
    );
  }

  Future<void> deletePost(int postId) async {
    await _client.dio.delete(
      ApiConstants.deletePostPath(postId),
      options: await _client.authOptions(),
    );
  }

  Future<void> likePost(int postId, {String reactionType = 'love'}) async {
    await _client.dio.post(
      ApiConstants.likesPath,
      data: LikeCreateRequest(
        targetId: postId,
        targetType: 'post',
        reactionType: reactionType,
      ).toJson(),
      options: await _client.authOptions(),
    );
  }

  Future<void> unlikePost(int postId) async {
    await _client.dio.delete(
      ApiConstants.likeTargetPath('post', postId),
      options: await _client.authOptions(),
    );
  }

  int _newestPostFirst(Post a, Post b) {
    return compareNewestFirst(
      firstDate: a.createdAt,
      secondDate: b.createdAt,
      firstId: a.id,
      secondId: b.id,
    );
  }
}
