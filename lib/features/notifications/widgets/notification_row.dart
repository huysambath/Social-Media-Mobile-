import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'package:flutter_basic/core/constants/api_constants.dart';
import 'package:flutter_basic/core/widgets/reaction_animation.dart';
import 'package:flutter_basic/core/widgets/reaction_picker.dart';
import 'package:flutter_basic/features/friends/widgets/follow_button.dart';
import 'package:flutter_basic/features/notifications/models/app_notification.dart';

const _blue = Color(0xFF2563EB);

/// One line in the list: avatar with a badge, "**Name** did a thing.", and
/// how long ago it happened. Swipe left to delete it.
class NotificationRow extends StatelessWidget {
  const NotificationRow({
    required this.notification,
    required this.onTap,
    required this.onDelete,
  });

  final AppNotification notification;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: ValueKey(notification.id),
      direction: DismissDirection.endToStart,
      background: const _DeleteBackground(),
      onDismissed: (_) => onDelete(),
      child: Material(
        // Unread rows carry a faint blue wash, so they are countable at a
        // glance without an extra dot.
        color: notification.isRead ? Colors.white : const Color(0xFFF2F7FF),
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _AvatarWithBadge(notification: notification),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(
                              text: notification.senderName,
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            TextSpan(text: notification.message),
                          ],
                        ),
                        style: const TextStyle(
                          color: Color(0xFF0F172A),
                          fontSize: 15,
                          height: 1.35,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Text(
                            notification.timeAgo,
                            style: const TextStyle(
                              color: Color(0xFF94A3B8),
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          if (notification.kind == NotificationKind.follow) ...[
                            const SizedBox(width: 10),
                            FollowButton(
                              userId: notification.senderId,
                              label: 'Follow Back',
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
                if (!notification.isRead) ...[
                  const SizedBox(width: 10),
                  Container(
                    margin: const EdgeInsets.only(top: 6),
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                      color: _blue,
                      shape: BoxShape.circle,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DeleteBackground extends StatelessWidget {
  const _DeleteBackground();

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFFDC2626),
      alignment: Alignment.centerRight,
      padding: const EdgeInsets.only(right: 22),
      child: const Icon(LucideIcons.trash2, color: Colors.white, size: 22),
    );
  }
}

/// The round photo with the little marker at its bottom-right corner.
class _AvatarWithBadge extends StatelessWidget {
  const _AvatarWithBadge({required this.notification});

  final AppNotification notification;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 48,
      height: 48,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          ClipOval(child: _SenderAvatar(imagePath: notification.senderImage)),
          Positioned(right: -2, bottom: -2, child: _Badge(notification)),
        ],
      ),
    );
  }
}

/// Uploads come back as a server path, so they go through [mediaUrl] the
/// same as every other picture in the app. A sender with no photo gets the
/// placeholder rather than a broken image.
class _SenderAvatar extends StatelessWidget {
  const _SenderAvatar({required this.imagePath});

  final String imagePath;

  @override
  Widget build(BuildContext context) {
    final url = ApiConstants.mediaUrl(imagePath);

    if (url.isEmpty) return const _AvatarFallback();

    return Image.network(
      url,
      width: 48,
      height: 48,
      fit: BoxFit.cover,
      errorBuilder: (_, _, _) => const _AvatarFallback(),
    );
  }
}

class _AvatarFallback extends StatelessWidget {
  const _AvatarFallback();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 48,
      height: 48,
      color: const Color(0xFFE2E8F0),
      alignment: Alignment.center,
      child: const Icon(LucideIcons.user, size: 22, color: Color(0xFF94A3B8)),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge(this.notification);

  final AppNotification notification;

  @override
  Widget build(BuildContext context) {
    if (notification.kind == NotificationKind.reaction) {
      final reaction = notification.reactionType == null
          ? null
          : findReaction(notification.reactionType!);

      // Falls back to a plain heart when the reaction type is missing or
      // unrecognized, instead of always showing the heart.
      if (reaction != null) {
        return Container(
          width: 22,
          height: 22,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 2),
          ),
          child: ReactionAnimation(
            assetPath: reaction.assetPath,
            width: 18,
            height: 18,
          ),
        );
      }
    }

    final (icon, color) = switch (notification.kind) {
      NotificationKind.reaction => (LucideIcons.heart, const Color(0xFFE11D48)),
      NotificationKind.comment => (
        LucideIcons.messageCircle,
        const Color(0xFF16A34A),
      ),
      NotificationKind.follow => (
        LucideIcons.userPlus,
        const Color(0xFF7C3AED),
      ),
      NotificationKind.share => (LucideIcons.squarePen, _blue),
      NotificationKind.other => (LucideIcons.bell, const Color(0xFF64748B)),
    };

    return Container(
      width: 22,
      height: 22,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 2),
      ),
      child: Icon(icon, size: 11, color: Colors.white),
    );
  }
}
