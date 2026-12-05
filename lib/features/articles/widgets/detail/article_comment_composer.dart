import 'package:flutter/material.dart';
import 'package:flutter_basic/core/widgets/logged_in_user_avatar.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class ArticleCommentComposer extends StatelessWidget {
  const ArticleCommentComposer({
    required this.controller,
    required this.characterCount,
    required this.replyTarget,
    required this.onChanged,
    required this.onCancelReply,
    required this.onSubmit,
  });

  static const maxLength = 1000;

  final TextEditingController controller;
  final int characterCount;
  final String? replyTarget;
  final ValueChanged<String> onChanged;
  final VoidCallback onCancelReply;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    final canSubmit = controller.text.trim().isNotEmpty;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (replyTarget != null)
          Row(
            children: [
              Expanded(
                child: Text(
                  'Replying to $replyTarget',
                  style: const TextStyle(
                    color: Color(0xFF64748B),
                    fontSize: 13,
                  ),
                ),
              ),
              IconButton(
                visualDensity: VisualDensity.compact,
                onPressed: onCancelReply,
                icon: const Icon(LucideIcons.x, size: 16),
              ),
            ],
          ),
        Row(
          children: [
            const LoggedInUserAvatar(radius: 18),
            const SizedBox(width: 10),
            Expanded(
              child: TextField(
                controller: controller,
                onChanged: onChanged,
                maxLength: maxLength,
                minLines: 1,
                maxLines: 3,
                decoration: InputDecoration(
                  counterText: '',
                  hintText: replyTarget == null
                      ? 'Write a comment...'
                      : 'Write a reply...',
                  filled: true,
                  fillColor: const Color(0xFFF8FAFC),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 11,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(22),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            IconButton.filled(
              onPressed: canSubmit ? onSubmit : null,
              style: IconButton.styleFrom(
                backgroundColor: const Color(0xFF2563EB),
                foregroundColor: Colors.white,
                disabledBackgroundColor: const Color(0xFF93C5FD),
                disabledForegroundColor: Colors.white,
              ),
              icon: const Icon(LucideIcons.send, size: 18),
            ),
          ],
        ),
        // Stays out of the way until the limit is actually in reach.
        if (characterCount > maxLength - 200)
          Padding(
            padding: const EdgeInsets.only(top: 4, right: 4),
            child: Align(
              alignment: Alignment.centerRight,
              child: Text(
                '$characterCount/$maxLength',
                style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 12),
              ),
            ),
          ),
      ],
    );
  }
}
