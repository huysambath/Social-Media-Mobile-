import 'package:flutter_basic/core/utils/date_time_utils.dart';
import 'package:flutter_basic/core/utils/json_utils.dart';
import 'package:flutter_basic/features/posts/models/post.dart';

class PostShare {
  const PostShare({
    required this.id,
    required this.postId,
    required this.userId,
    required this.userName,
    this.profileImage = '',
    required this.caption,
    required this.createdAt,
    required this.post,
    this.likeCount = 0,
    this.commentCount = 0,
    this.shareCount = 0,
    this.isLiked = false,
    this.reactionType = '',
  });

  final int id;
  final int postId;
  final int userId;
  final String userName;
  final String profileImage;
  final String caption;
  final DateTime? createdAt;
  final Post post;

  /// A share keeps its own reactions and comments, apart from the post it
  /// points at.
  final int likeCount;
  final int commentCount;
  final int shareCount;
  final bool isLiked;
  final String reactionType;

  factory PostShare.fromJson(Map<String, dynamic> json) {
    return PostShare(
      id: readInt(json['id']),
      postId: readInt(json['post_id']),
      userId: readInt(json['user_id']),
      userName: readString(json['user_name']),
      profileImage: readString(json['profile_image']),
      caption: readString(json['caption']),
      createdAt: parseServerDate(json['created_at']),
      post: Post.fromJson(readMap(json['post'])),
      likeCount: readInt(json['like_count']),
      commentCount: readInt(json['comment_count']),
      shareCount: readInt(json['share_count']),
      isLiked: readBool(json['is_liked']),
      reactionType: readString(json['reaction_type']),
    );
  }

  PostShare copyWith({
    int? likeCount,
    int? commentCount,
    int? shareCount,
    bool? isLiked,
    String? reactionType,
    String? caption,
  }) {
    return PostShare(
      id: id,
      postId: postId,
      userId: userId,
      userName: userName,
      profileImage: profileImage,
      caption: caption ?? this.caption,
      createdAt: createdAt,
      post: post,
      likeCount: likeCount ?? this.likeCount,
      commentCount: commentCount ?? this.commentCount,
      shareCount: shareCount ?? this.shareCount,
      isLiked: isLiked ?? this.isLiked,
      reactionType: reactionType ?? this.reactionType,
    );
  }
}
