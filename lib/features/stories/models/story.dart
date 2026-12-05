import 'package:flutter_basic/core/utils/date_time_utils.dart';
import 'package:flutter_basic/core/utils/json_utils.dart';
import 'package:flutter_basic/core/utils/user_text_utils.dart';

class Story {
  const Story({
    required this.id,
    required this.userId,
    required this.userName,
    this.firstName = '',
    this.lastName = '',
    this.profileImage = '',
    required this.mediaUrl,
    required this.mediaType,
    this.caption,
    required this.reactCount,
    this.isLiked = false,
    this.reactionType = '',
    required this.commentCount,
    required this.viewCount,
    this.isViewed = false,
    this.createdAt,
    this.expiresAt,
  });

  final int id;
  final int userId;
  final String userName;
  final String firstName;
  final String lastName;
  final String profileImage;
  final String mediaUrl;
  final String mediaType;
  final String? caption;
  final int reactCount;
  final bool isLiked;
  final String reactionType;
  final int commentCount;
  final int viewCount;
  final bool isViewed;
  final DateTime? createdAt;
  final DateTime? expiresAt;

  factory Story.fromJson(Map<String, dynamic> json) {
    final isLiked = readBool(json['is_liked']);
    final mediaUrl = readString(json['media_url']);
    final responseMediaType = readString(
      json['media_type'],
      fallback: 'image',
    ).trim().toLowerCase();
    final mediaType = responseMediaType == 'video' || _isVideoUrl(mediaUrl)
        ? 'video'
        : 'image';
    var reactionType = readString(json['reaction_type']).trim().toLowerCase();
    if (reactionType.isEmpty && isLiked) {
      reactionType = 'love';
    }

    return Story(
      id: readInt(json['id']),
      userId: readInt(json['user_id']),
      userName: readString(json['user_name']),
      firstName: readString(json['first_name']),
      lastName: readString(json['last_name']),
      profileImage: readString(json['profile_image']),
      mediaUrl: mediaUrl,
      mediaType: mediaType,
      caption: readNullableString(json['caption']),
      reactCount: readInt(json['react_count']),
      isLiked: isLiked,
      reactionType: reactionType,
      commentCount: readInt(json['comment_count']),
      viewCount: readInt(json['view_count']),
      isViewed: readBool(
        json['is_viewed'] ?? json['has_viewed'] ?? json['viewed'],
      ),
      createdAt: parseServerDate(json['created_at']),
      expiresAt: parseServerDate(json['expires_at']),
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

  bool get isVideo => mediaType == 'video' || _isVideoUrl(mediaUrl);

  Story copyWith({
    int? reactCount,
    bool? isLiked,
    String? reactionType,
    int? commentCount,
    int? viewCount,
    bool? isViewed,
  }) {
    return Story(
      id: id,
      userId: userId,
      userName: userName,
      firstName: firstName,
      lastName: lastName,
      profileImage: profileImage,
      mediaUrl: mediaUrl,
      mediaType: mediaType,
      caption: caption,
      reactCount: reactCount ?? this.reactCount,
      isLiked: isLiked ?? this.isLiked,
      reactionType: reactionType ?? this.reactionType,
      commentCount: commentCount ?? this.commentCount,
      viewCount: viewCount ?? this.viewCount,
      isViewed: isViewed ?? this.isViewed,
      createdAt: createdAt,
      expiresAt: expiresAt,
    );
  }
}

bool _isVideoUrl(String value) {
  final path = Uri.tryParse(value)?.path.toLowerCase() ?? value.toLowerCase();
  return path.endsWith('.mp4') ||
      path.endsWith('.webm') ||
      path.endsWith('.mov') ||
      path.endsWith('.m4v') ||
      path.endsWith('.ogg');
}
