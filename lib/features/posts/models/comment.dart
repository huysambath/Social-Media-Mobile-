import 'package:flutter_basic/core/utils/date_time_utils.dart';
import 'package:flutter_basic/core/utils/json_utils.dart';
import 'package:flutter_basic/core/utils/user_text_utils.dart';

class Comment {
  const Comment({
    required this.id,
    required this.postId,
    required this.content,
    this.userId,
    this.parentId,
    this.statusId = 1,
    this.firstName = '',
    this.lastName = '',
    this.userName = '',
    this.profileImage = '',
    this.createdAt,
    this.updatedAt,
    this.images = const [],
  });

  final int id;
  final int postId;
  final int? userId;
  final int? parentId;
  final int statusId;
  final String firstName;
  final String lastName;
  final String userName;
  final String profileImage;
  final String content;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final List<CommentImage> images;

  factory Comment.fromJson(Map<String, dynamic> json) {
    final user = readMap(json['user']);

    return Comment(
      id: readInt(json['id'] ?? json['comment_id']),
      postId: readInt(json['post_id']),
      userId: _readNullableInt(json['user_id'] ?? user['id']),
      parentId: _readNullableInt(json['parent_id']),
      statusId: readInt(json['status_id'] ?? 1),
      content: readString(json['content']),
      firstName: readString(json['first_name'] ?? user['first_name']),
      lastName: readString(json['last_name'] ?? user['last_name']),
      userName: readString(
        json['user_name'] ??
            json['username'] ??
            user['user_name'] ??
            user['username'],
      ),
      profileImage: readString(json['profile_image'] ?? user['profile_image']),
      createdAt: parseServerDate(json['created_at']),
      updatedAt: parseServerDate(json['updated_at']),
      images: _readImages(json['images']),
    );
  }

  String get displayName => buildDisplayName(
    firstName: firstName,
    lastName: lastName,
    userName: userName,
  );

  String get initials => buildInitials(
    firstName: firstName,
    lastName: lastName,
    userName: userName,
  );

  String get timeAgo => formatTimeAgo(createdAt);

  static int? _readNullableInt(dynamic value) {
    final number = readNullableInt(value);
    if (number == 0) return null;
    return number;
  }

  static List<CommentImage> _readImages(dynamic value) {
    final images = <CommentImage>[];

    for (final imageJson in readList(value)) {
      if (imageJson is Map<String, dynamic>) {
        images.add(CommentImage.fromJson(imageJson));
      }
    }

    return images;
  }
}

class CommentImage {
  const CommentImage({
    required this.id,
    required this.commentId,
    required this.imageUrl,
    required this.order,
    this.createdAt,
  });

  final int id;
  final int commentId;
  final String imageUrl;
  final int order;
  final DateTime? createdAt;

  factory CommentImage.fromJson(Map<String, dynamic> json) {
    return CommentImage(
      id: readInt(json['id']),
      commentId: readInt(json['comment_id']),
      imageUrl: readString(json['image_url']),
      order: readInt(json['order']),
      createdAt: parseServerDate(json['created_at']),
    );
  }
}
