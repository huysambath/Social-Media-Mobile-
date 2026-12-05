import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:flutter_basic/core/utils/user_text_utils.dart';
import 'package:flutter_basic/core/widgets/logged_in_user_avatar.dart';
import 'package:flutter_basic/features/auth/provider/auth_provider.dart';
import 'package:flutter_basic/features/friends/models/follow_user.dart';
import 'package:flutter_basic/features/friends/providers/follow_provider.dart';
import 'package:flutter_basic/features/friends/services/follow_service.dart';
import 'package:flutter_basic/features/home/providers/main_tab_provider.dart';
import 'package:flutter_basic/features/profile/screens/user_profile_screen.dart';

enum FollowListMode { followers, following }

/// Shows the followers or following list for [userId], with a switch to
/// move between the two, matching the counts shown on the profile.
class FollowListScreen extends StatefulWidget {
  const FollowListScreen({
    required this.userId,
    required this.displayName,
    this.initialMode = FollowListMode.followers,
  });

  final int userId;
  final String displayName;
  final FollowListMode initialMode;

  @override
  State<FollowListScreen> createState() => _FollowListScreenState();
}

class _FollowListScreenState extends State<FollowListScreen> {
  final followService = FollowService();

  late FollowListMode mode = widget.initialMode;
  bool isLoading = true;
  String? errorMessage;
  List<FollowUser> users = [];

  @override
  void initState() {
    super.initState();
    loadUsers();
  }

  Future<void> loadUsers() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final result = mode == FollowListMode.followers
          ? await followService.getFollowers(widget.userId)
          : await followService.getFollowing(widget.userId);
      if (!mounted) return;

      setState(() {
        users = result.users;
        isLoading = false;
      });
    } catch (_) {
      if (!mounted) return;

      setState(() {
        errorMessage = 'Could not load the list. Please try again.';
        isLoading = false;
      });
    }
  }

  void selectMode(FollowListMode newMode) {
    if (newMode == mode) return;

    setState(() => mode = newMode);
    loadUsers();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: const Color(0xFF111827),
        title: Text(
          widget.displayName,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
      ),
      body: Column(
        children: [
          buildModeSwitch(),
          const Divider(height: 1, color: Color(0xFFE5E7EB)),
          Expanded(child: buildBody()),
        ],
      ),
    );
  }

  Widget buildModeSwitch() {
    return Row(
      children: [
        Expanded(
          child: _ModeTabButton(
            label: 'Followers',
            isSelected: mode == FollowListMode.followers,
            onTap: () => selectMode(FollowListMode.followers),
          ),
        ),
        Expanded(
          child: _ModeTabButton(
            label: 'Following',
            isSelected: mode == FollowListMode.following,
            onTap: () => selectMode(FollowListMode.following),
          ),
        ),
      ],
    );
  }

  Widget buildBody() {
    if (isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (errorMessage != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(errorMessage!),
            TextButton(onPressed: loadUsers, child: const Text('Retry')),
          ],
        ),
      );
    }

    if (users.isEmpty) {
      return Center(
        child: Text(
          mode == FollowListMode.followers
              ? 'No followers yet.'
              : 'Not following anyone yet.',
          style: const TextStyle(color: Color(0xFF6B7280), fontSize: 15),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: loadUsers,
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        itemCount: users.length,
        separatorBuilder: (context, index) => const SizedBox(height: 4),
        itemBuilder: (context, index) =>
            _FollowUserTile(user: users[index], mode: mode),
      ),
    );
  }
}

class _ModeTabButton extends StatelessWidget {
  const _ModeTabButton({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: isSelected ? const Color(0xFF111827) : Colors.transparent,
              width: 2,
            ),
          ),
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              color: isSelected
                  ? const Color(0xFF111827)
                  : const Color(0xFF8A96AA),
              fontSize: 15,
              fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}

class _FollowUserTile extends StatelessWidget {
  const _FollowUserTile({required this.user, required this.mode});

  final FollowUser user;
  final FollowListMode mode;

  String get displayName => buildDisplayName(
    firstName: user.firstName,
    lastName: user.lastName,
    userName: user.userName,
  );

  String get initials => buildInitials(
    firstName: user.firstName,
    lastName: user.lastName,
    userName: user.userName,
  );

  void openProfile(BuildContext context) {
    // Your own row goes back to your profile tab, not a visitor's view of it.
    if (user.id == context.read<AuthProvider>().userId) {
      context.read<MainTabProvider>().select(MainTabProvider.profile);
      Navigator.of(context).popUntil((route) => route.isFirst);
      return;
    }

    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => UserProfileScreen(
          userId: user.id,
          displayName: displayName,
          userName: user.userName,
          profileImage: user.profileImage,
          initials: initials,
        ),
      ),
    );
  }

  Future<void> toggleFollow(BuildContext context) async {
    final success = await context.read<FollowProvider>().toggleFollow(
      user.id,
    );
    if (success || !context.mounted) return;

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Could not update follow')));
  }

  @override
  Widget build(BuildContext context) {
    final followProvider = context.watch<FollowProvider>();
    final isMe = user.id == context.watch<AuthProvider>().userId;
    final isFollowing = followProvider.isFollowing(user.id);
    final isUpdating = followProvider.isUpdating(user.id);
    // This row is someone who already follows you, so if you don't follow
    // them back yet the button should read "Follow back", not "Follow".
    final label = isFollowing
        ? 'Following'
        : (mode == FollowListMode.followers ? 'Follow back' : 'Follow');

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(
            child: InkWell(
              borderRadius: BorderRadius.circular(10),
              onTap: () => openProfile(context),
              child: Row(
                children: [
                  UserProfileAvatar(
                    radius: 22,
                    profileImage: user.profileImage,
                    initials: initials,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          displayName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 14.5,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '@${user.userName}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Color(0xFF64748B),
                            fontSize: 12.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (!isMe) ...[
            const SizedBox(width: 8),
            OutlinedButton(
              onPressed: isUpdating ? null : () => toggleFollow(context),
              style: OutlinedButton.styleFrom(
                backgroundColor: isFollowing
                    ? Colors.white
                    : const Color(0xFF2563EB),
                foregroundColor: isFollowing
                    ? const Color(0xFF475569)
                    : Colors.white,
                side: BorderSide(
                  color: isFollowing
                      ? const Color(0xFFCBD5E1)
                      : const Color(0xFF2563EB),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 12),
                minimumSize: const Size(0, 32),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                textStyle: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: Text(label),
            ),
          ],
        ],
      ),
    );
  }
}
