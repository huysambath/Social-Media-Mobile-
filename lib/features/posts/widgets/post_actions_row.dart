import 'package:flutter/material.dart';
import 'package:flutter_basic/features/posts/providers/save_provider.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

import 'package:flutter_basic/features/posts/models/post.dart';
import 'package:flutter_basic/features/posts/providers/post_provider.dart';
import 'package:flutter_basic/features/posts/widgets/post_comments_sheet.dart';
import 'package:flutter_basic/features/posts/widgets/share_post_sheet.dart';
import 'package:flutter_basic/core/widgets/reaction_animation.dart';
import 'package:flutter_basic/core/widgets/reaction_picker.dart';

class PostActionsRow extends StatelessWidget {
  const PostActionsRow({required this.post});

  final Post post;

  @override
  Widget build(BuildContext context) {
    final postProvider = context.watch<PostProvider>();
    final currentPost = postProvider.getPostById(post.id) ?? post;
    final isLikeUpdating = postProvider.isLikeUpdating(currentPost.id);
    final reaction = findReaction(currentPost.reactionType);

    return Row(
      children: [
        _PostStatChip(
          icon: reaction == null ? LucideIcons.heart : null,
          reactionAsset: reaction?.assetPath,
          value: currentPost.likeCount,
          color: reaction?.color ?? const Color(0xFF334155),
          onTap: isLikeUpdating
              ? null
              : () => _toggleLike(context, postProvider, currentPost.id),
          onLongPress: isLikeUpdating
              ? null
              : (anchorContext) =>
                    _chooseReaction(anchorContext, postProvider, currentPost),
        ),
        const SizedBox(width: 8),
        _PostStatChip(
          icon: LucideIcons.messageCircle,
          value: currentPost.commentCount,
          onTap: () => _openComments(context, postProvider, currentPost),
        ),
        const SizedBox(width: 8),
        _PostStatChip(
          icon: Icons.share,
          value: currentPost.shareCount,
          onTap: () => showSharePostSheet(context, postId: currentPost.id),
        ),
        const Spacer(),
        _PostSaveButton(post: currentPost),
      ],
    );
  }

  Future<void> _toggleLike(
    BuildContext context,
    PostProvider postProvider,
    int postId,
  ) async {
    final success = await postProvider.toggleLike(postId);
    if (success || !context.mounted) return;

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Could not update like')));
  }

  Future<void> _chooseReaction(
    BuildContext context,
    PostProvider postProvider,
    Post post,
  ) async {
    final reaction = await showReactionPicker(
      context,
      selectedValue: post.reactionType,
    );
    if (reaction == null || !context.mounted) return;

    final success = await postProvider.reactToPost(post.id, reaction.value);
    if (success || !context.mounted) return;

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Could not update reaction')));
  }

  void _openComments(
    BuildContext context,
    PostProvider postProvider,
    Post post,
  ) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        final keyboardHeight = MediaQuery.viewInsetsOf(context).bottom;

        return Padding(
          padding: EdgeInsets.only(bottom: keyboardHeight),
          child: FractionallySizedBox(
            heightFactor: 0.58,
            child: PostCommentsSheet(
              post: post,
              onCommentCountChanged: (count) {
                postProvider.updateCommentCount(post.id, count);
              },
            ),
          ),
        );
      },
    );
  }
}

class _PostStatChip extends StatelessWidget {
  const _PostStatChip({
    this.icon,
    this.reactionAsset,
    required this.value,
    this.color = const Color(0xFF334155),
    this.onTap,
    this.onLongPress,
  }) : assert(icon != null || reactionAsset != null);

  final IconData? icon;
  final String? reactionAsset;
  final int value;
  final Color color;
  final VoidCallback? onTap;
  final ValueChanged<BuildContext>? onLongPress;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        onLongPress: onLongPress == null ? null : () => onLongPress!(context),
        borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (reactionAsset != null)
                ReactionAnimation(
                  assetPath: reactionAsset!,
                  width: 28,
                  height: 28,
                  fit: BoxFit.contain,
                )
              else
                Icon(icon, size: 20, color: color),
              const SizedBox(width: 6),
              Text(
                value.toString(),
                style: TextStyle(
                  color: color,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PostSaveButton extends StatelessWidget {
  const _PostSaveButton({required this.post});

  final Post post;

  @override
  Widget build(BuildContext context) {
    final saveProvider = context.watch<SaveProvider>();
    final isSaved = saveProvider.isSaved(post.id);
    final isUpdating = saveProvider.isUpdating(post.id);

    return Material(
      color: Colors.transparent,
      child: Tooltip(
        message: isSaved ? 'Remove saved post' : 'Save post',
        child: InkWell(
          onTap: isUpdating
              ? null
              : () async {
                  final success = await saveProvider.toggleSave(post);

                  if (!success && context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Could not update saved post'),
                      ),
                    );
                  }
                },
          customBorder: const CircleBorder(),
          child: SizedBox(
            width: 36,
            height: 36,
            child: isUpdating
                ? const Padding(
                    padding: EdgeInsets.all(9),
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Icon(
                    isSaved ? Icons.bookmark : LucideIcons.bookmark,
                    color: isSaved
                        ? Color.fromARGB(255, 57, 130, 255)
                        : const Color(0xFF334155),
                    size: 21,
                  ),
          ),
        ),
      ),
    );
  }
}
