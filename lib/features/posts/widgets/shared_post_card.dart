import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

import 'package:flutter_basic/core/utils/date_time_utils.dart';
import 'package:flutter_basic/core/utils/user_text_utils.dart';
import 'package:flutter_basic/features/auth/provider/auth_provider.dart';
import 'package:flutter_basic/features/friends/widgets/follow_button.dart';
import 'package:flutter_basic/features/posts/models/post_share.dart';
import 'package:flutter_basic/features/posts/providers/post_provider.dart';
import 'package:flutter_basic/core/widgets/logged_in_user_avatar.dart';
import 'package:flutter_basic/features/posts/widgets/share_actions_row.dart';
import 'package:flutter_basic/features/posts/widgets/post_menu_widgets.dart';
import 'package:flutter_basic/features/posts/widgets/report_post_sheet.dart';
import 'package:flutter_basic/features/posts/widgets/share_post_sheet.dart';
import 'package:flutter_basic/features/posts/widgets/user_post_card.dart';

class SharedPostCard extends StatelessWidget {
  const SharedPostCard({required this.share, this.horizontalPadding = 16});

  final PostShare share;
  final double horizontalPadding;

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final isCurrentUser = share.userId == auth.userId;
    final sharerName = isCurrentUser || share.userName.trim().isEmpty
        ? auth.displayName
        : share.userName;
    final sharerInitials = isCurrentUser
        ? auth.initials
        : buildInitials(userName: share.userName);
    final caption = share.caption.trim();

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFE2E8F0)),
          boxShadow: const [
            BoxShadow(
              color: Color(0x080F172A),
              blurRadius: 12,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Built the same way as the header on a post, so the name, the
            // follow button and the "..." line up identically.
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.all(2),
                  child: isCurrentUser
                      ? const LoggedInUserAvatar(radius: 20)
                      : UserProfileAvatar(
                          radius: 20,
                          profileImage: share.profileImage,
                          initials: sharerInitials,
                        ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 3),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Flexible(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                sharerName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Color(0xFF111827),
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 1),
                              PostTimeAndVisibility(
                                timeAgo: formatTimeAgo(share.createdAt),
                              ),
                            ],
                          ),
                        ),
                        if (!isCurrentUser) ...[
                          const SizedBox(width: 8),
                          Padding(
                            padding: const EdgeInsets.only(top: 2),
                            child: FollowButton(userId: share.userId),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                // The sharer gets edit/delete; everyone else can report it,
                // same as the "..." button on a regular post.
                if (isCurrentUser)
                  _ShareOptionsButton(share: share)
                else
                  _ShareReportButton(share: share),
              ],
            ),
            if (caption.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(
                caption,
                style: const TextStyle(
                  color: Color(0xFF111827),
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                  height: 1.35,
                ),
              ),
            ],
            const SizedBox(height: 12),
            UserPostCard(
              post: share.post,
              horizontalPadding: 0,
              isNested: true,
              showActions: false,
            ),
            const SizedBox(height: 12),
            // The row belongs to the share, so a reaction or a comment here
            // never lands on the post it points at.
            ShareActionsRow(share: share),
          ],
        ),
      ),
    );
  }
}

// The "..." button on shares from other people: report the post being shared.
class _ShareReportButton extends StatelessWidget {
  const _ShareReportButton({required this.share});

  final PostShare share;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 24,
      height: 24,
      child: IconButton(
        tooltip: 'Share options',
        onPressed: () => _openOptions(context),
        padding: EdgeInsets.zero,
        visualDensity: VisualDensity.compact,
        icon: const Icon(
          LucideIcons.moreHorizontal,
          color: Color(0xFF64748B),
          size: 21,
        ),
      ),
    );
  }

  Future<void> _openOptions(BuildContext context) async {
    final action = await showPostOptionsSheet(
      context: context,
      options: const [
        PostSheetOption(
          icon: LucideIcons.flag,
          text: 'Report post',
          value: 'report',
          color: Color(0xFFDC2626),
        ),
      ],
    );

    if (action != 'report' || !context.mounted) return;

    await showReportPostSheet(
      context,
      postId: share.postId,
      authorName: share.post.displayName,
    );
  }
}

// The "..." button on my own shares: edit the caption, or delete the share.
class _ShareOptionsButton extends StatelessWidget {
  const _ShareOptionsButton({required this.share});

  final PostShare share;

  int get shareId => share.id;

  @override
  Widget build(BuildContext context) {
    final postProvider = context.watch<PostProvider>();
    final isDeleting = postProvider.isShareDeleting(shareId);

    // Show a spinner instead of the menu while the delete is running.
    if (isDeleting) {
      return const SizedBox(
        width: 24,
        height: 24,
        child: Padding(
          padding: EdgeInsets.all(4),
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
      );
    }

    return SizedBox(
      width: 24,
      height: 24,
      child: IconButton(
        tooltip: 'Share options',
        onPressed: () => _openOptions(context, postProvider),
        padding: EdgeInsets.zero,
        visualDensity: VisualDensity.compact,
        icon: const Icon(
          LucideIcons.moreHorizontal,
          color: Color(0xFF64748B),
          size: 21,
        ),
      ),
    );
  }

  Future<void> _openOptions(
    BuildContext context,
    PostProvider postProvider,
  ) async {
    final action = await showPostOptionsSheet(
      context: context,
      options: const [
        PostSheetOption(
          icon: LucideIcons.penLine,
          text: 'Edit share',
          value: 'edit',
        ),
        PostSheetOption(
          icon: LucideIcons.trash2,
          text: 'Delete share',
          value: 'delete',
          color: Color(0xFFDC2626),
        ),
      ],
    );

    if (!context.mounted) return;

    if (action == 'edit') {
      await showSharePostSheet(
        context,
        postId: share.postId,
        shareId: shareId,
        initialCaption: share.caption,
      );
      return;
    }

    if (action != 'delete') return;

    await _confirmDelete(context, postProvider);
  }

  // Step 1: ask the user. Step 2: delete if they said yes.
  Future<void> _confirmDelete(
    BuildContext context,
    PostProvider postProvider,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      barrierColor: Colors.black54,
      builder: (dialogContext) {
        return DeleteConfirmDialog(
          message: 'Are you sure you want to remove this share?',
          onCancel: () => Navigator.pop(dialogContext, false),
          onDelete: () => Navigator.pop(dialogContext, true),
        );
      },
    );

    // The user tapped Cancel, or left the screen while the dialog was open.
    if (confirmed != true || !context.mounted) return;

    final success = await postProvider.deleteShare(shareId);
    if (success || !context.mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        behavior: SnackBarBehavior.floating,
        content: Text('Could not delete share. Please try again.'),
      ),
    );
  }
}
