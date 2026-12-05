import 'package:flutter/material.dart';
import 'package:flutter_basic/features/auth/provider/auth_provider.dart';
import 'package:flutter_basic/features/friends/providers/follow_provider.dart';
import 'package:flutter_basic/features/friends/screens/follow_list_screen.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

class ProfileBio extends StatelessWidget {
  const ProfileBio();

  @override
  Widget build(BuildContext context) {
    final bio = context.watch<AuthProvider>().bio?.trim() ?? '';
    final hasBio = bio.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          hasBio ? bio : 'Add a bio to tell people about yourself.',
          style: TextStyle(
            color: hasBio ? const Color(0xFF111827) : const Color(0xFF64748B),
            fontSize: 16,
            height: 1.35,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 5),
        const Row(
          children: [
            Icon(LucideIcons.mapPin, size: 16, color: Color(0xFF64748B)),
            SizedBox(width: 6),
            Text(
              'Phnom Penh, Cambodia',
              style: TextStyle(
                color: Color(0xFF64748B),
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class ProfileStats extends StatelessWidget {
  const ProfileStats();

  @override
  Widget build(BuildContext context) {
    final followProvider = context.watch<FollowProvider>();

    return Row(
      children: [
        GestureDetector(
          onTap: () => openFollowList(context, FollowListMode.following),
          child: _StatText(
            value: _formatCount(followProvider.followingCount),
            label: 'Following',
          ),
        ),
        const SizedBox(width: 22),
        GestureDetector(
          onTap: () => openFollowList(context, FollowListMode.followers),
          child: _StatText(
            value: _formatCount(followProvider.followerCount),
            label: 'Followers',
          ),
        ),
      ],
    );
  }

  void openFollowList(BuildContext context, FollowListMode mode) {
    final auth = context.read<AuthProvider>();
    final userId = auth.userId;
    if (userId == null) return;

    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => FollowListScreen(
          userId: userId,
          displayName: auth.displayName,
          initialMode: mode,
        ),
      ),
    );
  }

  String _formatCount(int count) {
    if (count >= 1000000) {
      return '${(count / 1000000).toStringAsFixed(1)}M';
    }
    if (count >= 1000) {
      return '${(count / 1000).toStringAsFixed(1)}K';
    }
    return count.toString();
  }
}

class _StatText extends StatelessWidget {
  const _StatText({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: value,
            style: const TextStyle(
              color: Color(0xFF111827),
              fontSize: 16,
              fontWeight: FontWeight.w800,
            ),
          ),
          TextSpan(
            text: ' $label',
            style: const TextStyle(
              color: Color(0xFF64748B),
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
