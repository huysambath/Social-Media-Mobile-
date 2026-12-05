import 'package:flutter_basic/core/utils/date_time_utils.dart';
import 'package:flutter_basic/core/utils/json_utils.dart';
import 'package:flutter_basic/features/posts/models/post.dart';

class SavedPost {
  const SavedPost({
    required this.savedId,
    required this.savedAt,
    required this.post,
  });

  final int savedId;
  final DateTime? savedAt;
  final Post post;

  factory SavedPost.fromJson(Map<String, dynamic> json) {
    return SavedPost(
      savedId: readInt(json['saved_id']),
      savedAt: parseServerDate(json['saved_at']),
      post: Post.fromJson(json),
    );
  }
}
