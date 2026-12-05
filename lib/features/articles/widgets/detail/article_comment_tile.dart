import 'package:flutter/material.dart';
import 'package:flutter_basic/core/widgets/logged_in_user_avatar.dart';
import 'package:flutter_basic/features/articles/models/article_comment.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class ArticleCommentTile extends StatelessWidget {
  const ArticleCommentTile({
    required this.comment,
    required this.isLiked,
    required this.onLikePressed,
    required this.onReplyPressed,
  });

  final ArticleComment comment;
  final bool isLiked;
  final VoidCallback onLikePressed;
  final VoidCallback onReplyPressed;

  @override
  Widget build(BuildContext context) {
    final isReply = comment.replyTo != null;
    final likeCount = isLiked ? comment.likes + 1 : comment.likes;

    return Padding(
      padding: EdgeInsets.only(left: isReply ? 50 : 0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (comment.profileImageUrl != null)
            UserProfileAvatar(
              radius: 18,
              profileImage: comment.profileImageUrl,
              initials: _initials,
            )
          else
            CircleAvatar(
              radius: 18,
              backgroundColor: const Color(0xFFE0F2FE),
              backgroundImage: comment.avatarPath == null
                  ? null
                  : AssetImage(comment.avatarPath!),
              child: comment.avatarPath == null
                  ? Text(
                      _initials,
                      style: const TextStyle(
                        color: Color(0xFF0369A1),
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                      ),
                    )
                  : null,
            ),
          const SizedBox(width: 10),
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFE5EAF3)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          comment.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        comment.timeAgo,
                        style: const TextStyle(
                          color: Color(0xFF94A3B8),
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 5),
                  Text.rich(
                    TextSpan(
                      style: const TextStyle(
                        color: Color(0xFF334155),
                        height: 1.4,
                      ),
                      children: [
                        if (comment.replyTo != null)
                          TextSpan(
                            text: '@${comment.replyTo} ',
                            style: const TextStyle(
                              color: Color.fromARGB(255, 80, 134, 250),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        TextSpan(text: comment.message),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      TextButton.icon(
                        onPressed: onLikePressed,
                        style: TextButton.styleFrom(
                          foregroundColor: isLiked
                              ? const Color(0xFFE11D48)
                              : const Color(0xFF64748B),
                          padding: EdgeInsets.zero,
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        icon: Icon(
                          isLiked ? Icons.favorite : LucideIcons.heart,
                          size: 17,
                        ),
                        label: Text('$likeCount'),
                      ),
                      const SizedBox(width: 18),
                      TextButton(
                        onPressed: onReplyPressed,
                        style: TextButton.styleFrom(
                          padding: EdgeInsets.zero,
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        child: const Text(
                          'Reply',
                          style: TextStyle(color: Colors.grey),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  String get _initials {
    final parts = comment.name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return '?';
    if (parts.length == 1) return parts.first[0].toUpperCase();

    return (parts.first[0] + parts.last[0]).toUpperCase();
  }
}
