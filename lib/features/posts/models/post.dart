import 'package:flutter_basic/core/utils/date_time_utils.dart';
import 'package:flutter_basic/core/utils/json_utils.dart';
import 'package:flutter_basic/core/utils/user_text_utils.dart';

class Post {
  final int id;
  final int userId;
  final String firstName;
  final String lastName;
  final String userName;
  final String profileImage;
  final String content;
  final DateTime? createdAt;
  final int likeCount;
  final int commentCount;
  final int shareCount;
  final bool isLiked;
  final String reactionType;
  final List<PostImage> images;

  const Post({
    required this.id,
    required this.userId,
    required this.firstName,
    required this.lastName,
    required this.userName,
    required this.profileImage,
    required this.content,
    this.createdAt,
    required this.likeCount,
    required this.commentCount,
    this.shareCount = 0,
    required this.isLiked,
    this.reactionType = '',
    required this.images,
  });

  factory Post.fromJson(Map<String, dynamic> json) {
    final isLiked = readBool(json['is_liked']);
    var reactionType = readString(json['reaction_type']).trim().toLowerCase();
    if (reactionType.isEmpty && isLiked) {
      reactionType = 'love';
    }

    final images = <PostImage>[];
    final mediaJson = readList(json['media']);
    final rawMedia = mediaJson.isNotEmpty
        ? mediaJson
        : readList(json['images']);
    for (final imageJson in rawMedia) {
      if (imageJson is Map<String, dynamic>) {
        images.add(PostImage.fromJson(imageJson));
      }
    }

    return Post(
      id: readInt(json['id']),
      userId: readInt(json['user_id']),
      firstName: readString(json['first_name']),
      lastName: readString(json['last_name']),
      userName: readString(json['user_name']),
      profileImage: readString(json['profile_image']),
      content: readString(json['content']),
      createdAt: parseServerDate(json['created_at']),
      likeCount: readInt(json['like_count']),
      commentCount: readInt(json['comment_count']),
      shareCount: readInt(json['share_count']),
      isLiked: isLiked,
      reactionType: reactionType,
      images: images,
    );
  }

  String get displayName => buildDisplayName(
    firstName: firstName,
    lastName: lastName,
    userName: userName,
    fallback: 'User #$userId',
  );

  String get initials => buildInitials(
    firstName: firstName,
    lastName: lastName,
    userName: userName,
  );

  String get timeAgo => formatTimeAgo(createdAt);

  bool get hasProfileImage => profileImage.trim().isNotEmpty;

  Post copyWith({
    String? content,
    int? likeCount,
    int? commentCount,
    int? shareCount,
    bool? isLiked,
    String? reactionType,
    List<PostImage>? images,
  }) {
    return Post(
      id: id,
      userId: userId,
      firstName: firstName,
      lastName: lastName,
      userName: userName,
      profileImage: profileImage,
      content: content ?? this.content,
      createdAt: createdAt,
      likeCount: likeCount ?? this.likeCount,
      commentCount: commentCount ?? this.commentCount,
      shareCount: shareCount ?? this.shareCount,
      isLiked: isLiked ?? this.isLiked,
      reactionType: reactionType ?? this.reactionType,
      images: images ?? this.images,
    );
  }
}

class PostImage {
  final int id;
  final int postId;
  final String mediaUrl;
  final String mediaType;
  final int order;

  const PostImage({
    required this.id,
    required this.postId,
    required this.mediaUrl,
    this.mediaType = 'image',
    required this.order,
  });

  factory PostImage.fromJson(Map<String, dynamic> json) {
    final mediaType = readString(
      json['media_type'],
      fallback: 'image',
    ).trim().toLowerCase();

    return PostImage(
      id: readInt(json['id']),
      postId: readInt(json['post_id']),
      mediaUrl: readString(json['media_url']).isNotEmpty
          ? readString(json['media_url'])
          : readString(json['image_url']),
      mediaType: mediaType == 'video' ? 'video' : 'image',
      order: readInt(json['order']),
    );
  }

  bool get isVideo => mediaType == 'video';
}
