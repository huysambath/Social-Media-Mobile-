import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

import 'package:flutter_basic/core/widgets/reaction_animation.dart';
import 'package:flutter_basic/core/widgets/reaction_picker.dart';
import 'package:flutter_basic/features/posts/models/post_share.dart';
import 'package:flutter_basic/features/posts/providers/post_provider.dart';
import 'package:flutter_basic/features/posts/providers/save_provider.dart';
import 'package:flutter_basic/features/posts/widgets/post_comments_sheet.dart';
import 'package:flutter_basic/features/posts/widgets/share_post_sheet.dart';

/// The like, comment, share and save row under a shared post.
///
/// The counts and the reaction belong to the share itself, not to the post
/// it points at, so a reaction here never touches the original post.
class ShareActionsRow extends StatelessWidget {
  const ShareActionsRow({required this.share});

  final PostShare share;

  @override
  Widget build(BuildContext context) {
    final postProvider = context.watch<PostProvider>();
    final currentShare = postProvider.getShareById(share.id) ?? share;
    final isLikeUpdating = postProvider.isShareLikeUpdating(currentShare.id);
    final reaction = findReaction(currentShare.reactionType);

    return Row(
      children: [
        _ShareStatChip(
          icon: reaction == null ? LucideIcons.heart : null,
          reactionAsset: reaction?.assetPath,
          value: currentShare.likeCount,
          color: reaction?.color ?? const Color(0xFF334155),
          onTap: isLikeUpdating
              ? null
              : () => _toggleLike(context, postProvider, currentShare.id),
          onLongPress: isLikeUpdating
              ? null
              : (anchorContext) =>
                    _chooseReaction(anchorContext, postProvider, currentShare),
        ),
        const SizedBox(width: 8),
        _ShareStatChip(
          icon: LucideIcons.messageCircle,
          value: currentShare.commentCount,
          onTap: () => _openComments(context, postProvider, currentShare),
        ),
        const SizedBox(width: 8),
        _ShareStatChip(
          icon: Icons.share,
          value: currentShare.shareCount,
          // Sharing again passes on the original post, like the web does.
          onTap: () => showSharePostSheet(context, postId: currentShare.postId),
        ),
        const Spacer(),
        // Saving still keeps the original post, the only thing that can be
        // saved.
        _ShareSaveButton(share: currentShare),
      ],
    );
  }

  Future<void> _toggleLike(
    BuildContext context,
    PostProvider postProvider,
    int shareId,
  ) async {
    final success = await postProvider.toggleShareLike(shareId);
    if (success || !context.mounted) return;

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Could not update like')));
  }

  Future<void> _chooseReaction(
    BuildContext context,
    PostProvider postProvider,
    PostShare share,
  ) async {
    final reaction = await showReactionPicker(
      context,
      selectedValue: share.reactionType,
    );
    if (reaction == null || !context.mounted) return;

    final success = await postProvider.reactToShare(share.id, reaction.value);
    if (success || !context.mounted) return;

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Could not update reaction')));
  }

  void _openComments(
    BuildContext context,
    PostProvider postProvider,
    PostShare share,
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
              post: share.post,
              shareId: share.id,
              onCommentCountChanged: (count) {
                postProvider.updateShareCommentCount(share.id, count);
              },
            ),
          ),
        );
      },
    );
  }
}

class _ShareStatChip extends StatelessWidget {
  const _ShareStatChip({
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

class _ShareSaveButton extends StatelessWidget {
  const _ShareSaveButton({required this.share});

  final PostShare share;

  @override
  Widget build(BuildContext context) {
    final saveProvider = context.watch<SaveProvider>();
    final isSaved = saveProvider.isSaved(share.post.id);
    final isUpdating = saveProvider.isUpdating(share.post.id);

    return Material(
      color: Colors.transparent,
      child: Tooltip(
        message: isSaved ? 'Remove saved post' : 'Save post',
        child: InkWell(
          onTap: isUpdating
              ? null
              : () async {
                  final success = await saveProvider.toggleSave(share.post);

                  if (!success && context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Could not update saved post'),
                      ),
                    );
                  }
                },
          borderRadius: BorderRadius.circular(18),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
            child: Icon(
              isSaved ? Icons.bookmark : Icons.bookmark_border,
              size: 22,
              color: isSaved
                  ? const Color(0xFF2563EB)
                  : const Color(0xFF334155),
            ),
          ),
        ),
      ),
    );
  }
}
