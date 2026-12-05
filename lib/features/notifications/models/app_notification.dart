import 'package:flutter_basic/core/utils/date_time_utils.dart';
import 'package:flutter_basic/core/utils/json_utils.dart';

/// What kind of thing happened. The API sends free text in `type`
/// ("post_reaction", "comment_replied", ...), so it is matched the same way
/// the web does rather than compared against a fixed list.
enum NotificationKind { reaction, comment, follow, share, other }

class AppNotification {
  const AppNotification({
    required this.id,
    required this.type,
    required this.senderId,
    required this.senderName,
    required this.senderImage,
    required this.targetType,
    required this.postId,
    required this.reactionType,
    required this.isRead,
    required this.createdAt,
  });

  final int id;
  final String type;
  final int senderId;
  final String senderName;
  final String senderImage;

  /// "post", "comment", ... Used to word a reaction correctly.
  final String targetType;

  /// The post this notification is ultimately about, already resolved by the
  /// API even when `targetType` is "comment" or "share" — so tapping a
  /// notification can jump straight to the right post.
  final int? postId;

  /// "like", "love", "haha", ... — which reaction this was, when the
  /// notification is a reaction. Matches [findReaction] in reaction_picker.
  final String? reactionType;

  final bool isRead;
  final DateTime? createdAt;

  factory AppNotification.fromJson(Map<String, dynamic> json) {
    final sender = readMap(json['sender']);

    final firstName = readString(sender['first_name']);
    final lastName = readString(sender['last_name']);
    final fullName = '$firstName $lastName'.trim();

    return AppNotification(
      id: readInt(json['id']),
      type: readString(json['type']),
      senderId: readInt(sender['id'], fallback: readInt(json['sender_id'])),
      senderName: fullName.isNotEmpty
          ? fullName
          : readString(sender['user_name'], fallback: 'Someone'),
      senderImage: readString(sender['profile_image']),
      targetType: readString(json['target_type']),
      postId: readNullableInt(json['post_id']),
      reactionType: readNullableString(json['reaction_type']),
      isRead: readBool(json['is_read']),
      createdAt: parseServerDate(json['created_at']),
    );
  }

  /// Same order of checks as the web panel: reactions are tested before
  /// comments because "comment_liked" reads as both, and replies before
  /// plain comments for the same reason.
  NotificationKind get kind {
    final value = type.toLowerCase();

    if (value.contains('follow')) return NotificationKind.follow;
    if (value.contains('share')) return NotificationKind.share;
    if (value.contains('reaction') || value.contains('like')) {
      return NotificationKind.reaction;
    }
    if (value.contains('repl') || value.contains('comment')) {
      return NotificationKind.comment;
    }
    if (value.contains('post_created')) return NotificationKind.share;

    return NotificationKind.other;
  }

  /// The part after the name, so the name can stay bold on its own.
  String get message {
    final value = type.toLowerCase();

    return switch (kind) {
      NotificationKind.follow => ' started following you.',
      NotificationKind.share =>
        value.contains('post_created')
            ? ' shared a new post.'
            : ' shared your post.',
      NotificationKind.reaction =>
        value.contains('comment')
            ? ' reacted to your comment.'
            : ' reacted to your post.',
      NotificationKind.comment =>
        value.contains('repl')
            ? ' replied to your comment.'
            : ' commented on your post.',
      NotificationKind.other => ' sent you a notification.',
    };
  }

  String get timeAgo => formatTimeAgo(createdAt);

  AppNotification copyWith({bool? isRead}) {
    return AppNotification(
      id: id,
      type: type,
      senderId: senderId,
      senderName: senderName,
      senderImage: senderImage,
      targetType: targetType,
      postId: postId,
      reactionType: reactionType,
      isRead: isRead ?? this.isRead,
      createdAt: createdAt,
    );
  }
}

/// One page of notifications, plus how many there are altogether.
class NotificationList {
  const NotificationList({required this.notifications, required this.total});

  final List<AppNotification> notifications;
  final int total;

  factory NotificationList.fromResponse(dynamic responseData) {
    final response = readMap(responseData);
    final data = readMap(response['data']);
    final items = readList(data['notifications']);

    return NotificationList(
      notifications: [
        for (final item in items)
          if (item is Map<String, dynamic>) AppNotification.fromJson(item),
      ],
      total: readInt(data['total'], fallback: readInt(response['total'])),
    );
  }
}
