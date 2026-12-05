import 'package:flutter/material.dart';
import 'package:flutter_basic/features/friends/providers/follow_provider.dart';
import 'package:provider/provider.dart';

class FollowButton extends StatelessWidget {
  const FollowButton({required this.userId, this.label});

  final int userId;

  /// Overrides the not-yet-following label. Left unset, it's picked
  /// automatically: "Follow Back" when [userId] already follows you,
  /// otherwise "Follow".
  final String? label;

  @override
  Widget build(BuildContext context) {
    final followProvider = context.watch<FollowProvider>();
    final isFollowing = followProvider.isFollowing(userId);
    final isUpdating = followProvider.isUpdating(userId);
    final notFollowingLabel =
        label ?? (followProvider.followsMe(userId) ? 'Follow Back' : 'Follow');

    return TextButton(
      onPressed: isUpdating ? null : () => toggleFollow(context),
      style: TextButton.styleFrom(
        foregroundColor: isFollowing
            ? const Color(0xFF475569)
            : const Color(0xFF2563EB),
        minimumSize: const Size(0, 24),
        padding: const EdgeInsets.symmetric(horizontal: 4),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        visualDensity: VisualDensity.compact,
      ),
      child: Text(
        isFollowing ? 'Following' : notFollowingLabel,
        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
      ),
    );
  }

  Future<void> toggleFollow(BuildContext context) async {
    final success = await context.read<FollowProvider>().toggleFollow(userId);
    if (success || !context.mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        behavior: SnackBarBehavior.floating,
        content: Text('Could not update follow. Please try again.'),
      ),
    );
  }
}
