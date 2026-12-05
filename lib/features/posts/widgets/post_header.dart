import 'package:flutter/material.dart';
import 'package:flutter_basic/core/constants/api_constants.dart';
import 'package:flutter_basic/features/auth/provider/auth_provider.dart';

import 'package:flutter_basic/features/home/providers/main_tab_provider.dart';
import 'package:flutter_basic/features/posts/models/post.dart';
import 'package:flutter_basic/features/posts/widgets/post_menu_widgets.dart';
import 'package:flutter_basic/features/posts/widgets/report_post_sheet.dart';
import 'package:flutter_basic/features/profile/screens/user_profile_screen.dart';
import 'package:flutter_basic/features/friends/widgets/follow_button.dart';
import 'package:flutter_basic/features/posts/providers/post_provider.dart';
import 'package:flutter_basic/features/posts/screens/post_edit_screen.dart';
import 'package:flutter_basic/core/widgets/logged_in_user_avatar.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

class PostHeader extends StatelessWidget {
  const PostHeader({
    required this.post,
    this.showOptions = true,
    this.showFollow = true,
  });

  final Post post;
  final bool showOptions;

  /// Off for the post inside a share, where the actions belong to the share.
  final bool showFollow;

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final hasMatchingUserId = auth.userId != null && auth.userId == post.userId;
    final hasMatchingUserName =
        auth.userName != null &&
        auth.userName!.trim().isNotEmpty &&
        auth.userName!.trim() == post.userName.trim();
    final isLoggedInUserPost = hasMatchingUserId || hasMatchingUserName;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.all(2),
          child: GestureDetector(
            // Tapping the photo opens that person's profile.
            onTap: () =>
                _openProfile(context, isLoggedInUserPost: isLoggedInUserPost),
            child: _PostAvatar(
              post: post,
              isLoggedInUserPost: isLoggedInUserPost,
              profileImage: auth.profileImage,
              initials: auth.initials,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _PostUserInfo(
            post: post,
            displayName: isLoggedInUserPost
                ? auth.displayName
                : post.displayName,
            showFollow: showFollow && !isLoggedInUserPost,
            optionsButton: showOptions
                ? isLoggedInUserPost
                      ? _MoreButton(post: post)
                      : _PostOptionsButton(post: post)
                : null,
          ),
        ),
      ],
    );
  }

  void _openProfile(BuildContext context, {required bool isLoggedInUserPost}) {
    // Your own photo goes to your profile tab, not a visitor's view of it.
    if (isLoggedInUserPost) {
      Navigator.of(context).popUntil((route) => route.isFirst);
      context.read<MainTabProvider>().select(MainTabProvider.profile);
      return;
    }

    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => UserProfileScreen(
          userId: post.userId,
          displayName: post.displayName,
          userName: post.userName,
          profileImage: post.profileImage,
          initials: post.initials,
        ),
      ),
    );
  }
}

class _PostUserInfo extends StatelessWidget {
  const _PostUserInfo({
    required this.post,
    required this.displayName,
    required this.showFollow,
    this.optionsButton,
  });

  final Post post;
  final String displayName;
  final bool showFollow;
  final Widget? optionsButton;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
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
                        displayName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Color(0xFF111827),
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 1),
                      PostTimeAndVisibility(timeAgo: post.timeAgo),
                    ],
                  ),
                ),
                if (showFollow) ...[
                  const SizedBox(width: 8),
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: FollowButton(userId: post.userId),
                  ),
                ],
              ],
            ),
          ),
        ),
        if (optionsButton != null) ...[
          const SizedBox(width: 8),
          optionsButton!,
        ],
      ],
    );
  }
}

class _MoreButton extends StatelessWidget {
  const _MoreButton({required this.post});

  final Post post;

  @override
  Widget build(BuildContext context) {
    final postProvider = context.watch<PostProvider>();
    final isDeleting = postProvider.isPostDeleting(post.id);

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
        tooltip: 'Post options',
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
          icon: LucideIcons.squarePen,
          text: 'Edit post',
          value: 'edit',
        ),
        PostSheetOption(
          icon: LucideIcons.trash2,
          text: 'Delete post',
          value: 'delete',
          color: Color(0xFFDC2626),
        ),
      ],
    );

    if (!context.mounted) return;

    if (action == 'edit') {
      _openEdit(context);
    } else if (action == 'delete') {
      await _confirmDelete(context, postProvider);
    }
  }

  void _openEdit(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => EditPostScreen(post: post)),
    );
  }

  Future<void> _confirmDelete(
    BuildContext context,
    PostProvider postProvider,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      barrierColor: Colors.black54,
      builder: (dialogContext) {
        return DeleteConfirmDialog(
          message: 'Are you sure you want to remove this post?',
          onCancel: () => Navigator.pop(dialogContext, false),
          onDelete: () => Navigator.pop(dialogContext, true),
        );
      },
    );

    if (confirmed != true || !context.mounted) return;

    final success = await postProvider.deletePost(post.id);
    if (success || !context.mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        behavior: SnackBarBehavior.floating,
        content: Text('Could not delete post. Please try again.'),
      ),
    );
  }
}

class _PostOptionsButton extends StatelessWidget {
  const _PostOptionsButton({required this.post});

  final Post post;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 24,
      height: 24,
      child: IconButton(
        tooltip: 'Post options',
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
      postId: post.id,
      authorName: post.displayName,
    );
  }
}

class _PostAvatar extends StatelessWidget {
  const _PostAvatar({
    required this.post,
    required this.isLoggedInUserPost,
    required this.profileImage,
    required this.initials,
  });

  final Post post;
  final bool isLoggedInUserPost;
  final String? profileImage;
  final String initials;

  @override
  Widget build(BuildContext context) {
    if (isLoggedInUserPost) {
      return UserProfileAvatar(
        radius: 20,
        profileImage: profileImage,
        initials: initials,
      );
    }

    if (post.hasProfileImage) {
      return CircleAvatar(
        radius: 20,
        backgroundColor: const Color(0xFFF3F4F6),
        backgroundImage: NetworkImage(ApiConstants.mediaUrl(post.profileImage)),
      );
    }

    return CircleAvatar(
      radius: 20,
      child: Text(
        post.initials,
        style: const TextStyle(fontWeight: FontWeight.w700),
      ),
    );
  }
}
