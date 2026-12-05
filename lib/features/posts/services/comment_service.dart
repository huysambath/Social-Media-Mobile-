import 'package:flutter_basic/core/constants/api_constants.dart';
import 'package:flutter_basic/core/network/api_client.dart';
import 'package:flutter_basic/core/utils/json_utils.dart';
import 'package:flutter_basic/features/posts/models/comment.dart';

class CommentService {
  CommentService({ApiClient? client}) {
    _client = client ?? ApiClient();
  }

  late final ApiClient _client;

  Future<List<Comment>> fetchComments(int postId) async {
    final response = await _client.dio.get(
      ApiConstants.commentsForPostPath(postId),
      options: await _client.authOptions(),
    );

    final commentJsonList = _findList(
      response.data,
      keys: ['comments', 'data'],
    );
    final comments = <Comment>[];

    for (final commentJson in commentJsonList) {
      if (commentJson is Map<String, dynamic>) {
        comments.add(Comment.fromJson(commentJson));
      }
    }

    return comments;
  }

  Future<void> createComment({
    required int postId,
    required String content,
    int? parentId,
    List<String> imageUrls = const [],
  }) async {
    await _client.dio.post(
      ApiConstants.createCommentPath,
      data: {
        'post_id': postId,
        'parent_id': parentId,
        'content': content,
        'image_urls': imageUrls,
      },
      options: await _client.authOptions(),
    );
  }

  // Comments written on a share, not on the post it points at.
  Future<List<Comment>> fetchShareComments(int shareId) async {
    final response = await _client.dio.get(
      ApiConstants.commentsForSharePath(shareId),
      options: await _client.authOptions(),
    );

    final commentJsonList = _findList(
      response.data,
      keys: ['comments', 'data'],
    );
    final comments = <Comment>[];

    for (final commentJson in commentJsonList) {
      if (commentJson is Map<String, dynamic>) {
        comments.add(Comment.fromJson(commentJson));
      }
    }

    return comments;
  }

  Future<void> createShareComment({
    required int shareId,
    required String content,
    int? parentId,
    List<String> imageUrls = const [],
  }) async {
    await _client.dio.post(
      ApiConstants.createShareCommentPath,
      data: {
        'share_id': shareId,
        'parent_id': parentId,
        'content': content,
        'image_urls': imageUrls,
      },
      options: await _client.authOptions(),
    );
  }

  Future<void> deleteShareComment(int commentId) async {
    await _client.dio.delete(
      ApiConstants.deleteShareCommentPath(commentId),
      options: await _client.authOptions(),
    );
  }

  Future<void> deleteComment(int commentId) async {
    await _client.dio.delete(
      ApiConstants.deleteCommentPath(commentId),
      options: await _client.authOptions(),
    );
  }

  List<dynamic> _findList(dynamic value, {required List<String> keys}) {
    if (value is List) return value;

    final json = readMap(value);
    for (final key in keys) {
      final item = json[key];
      if (item is List) return item;
      if (item is Map<String, dynamic>) {
        final nested = _findList(item, keys: keys);
        if (nested.isNotEmpty) return nested;
      }
    }

    return const [];
  }
}
