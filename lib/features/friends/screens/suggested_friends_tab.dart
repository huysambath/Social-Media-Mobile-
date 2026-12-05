import 'package:flutter/material.dart';
import 'package:flutter_basic/features/auth/provider/auth_provider.dart';
import 'package:flutter_basic/features/friends/models/suggested_friend.dart';
import 'package:flutter_basic/features/friends/providers/follow_provider.dart';
import 'package:flutter_basic/features/friends/providers/suggested_friends_provider.dart';
import 'package:flutter_basic/features/home/providers/main_tab_provider.dart';
import 'package:flutter_basic/features/profile/screens/user_profile_screen.dart';
import 'package:flutter_basic/core/widgets/logged_in_user_avatar.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

class SuggestedFriendsTab extends StatefulWidget {
  const SuggestedFriendsTab();

  @override
  State<SuggestedFriendsTab> createState() => _SuggestedFriendsTabState();
}

class _SuggestedFriendsTabState extends State<SuggestedFriendsTab> {
  final searchController = TextEditingController();
  int? loadedUserId;

  // Load the list after the logged-in user is available.
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    final userId = context.watch<AuthProvider>().userId;
    if (userId == null || userId == loadedUserId) return;

    loadedUserId = userId;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<SuggestedFriendsProvider>().loadFriends(userId);
    });
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  Future<void> refreshFriends() async {
    final userId = context.read<AuthProvider>().userId;
    if (userId == null) return;

    final friendsProvider = context.read<SuggestedFriendsProvider>();
    final followProvider = context.read<FollowProvider>();

    await friendsProvider.loadFriends(userId, force: true);
    await followProvider.loadFollows(userId);
  }

  List<SuggestedFriend> searchFriends(List<SuggestedFriend> friends) {
    final search = searchController.text.trim().toLowerCase();
    if (search.isEmpty) return friends;

    return friends.where((friend) {
      final name = friend.displayName.toLowerCase();
      final username = friend.userName.toLowerCase();
      return name.contains(search) || username.contains(search);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<SuggestedFriendsProvider>();
    final friends = searchFriends(provider.friends);

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Suggested friends',
                    style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'People you may know',
                    style: TextStyle(color: Color(0xFF64748B)),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: searchController,
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                      hintText: 'Search people',
                      prefixIcon: const Icon(LucideIcons.search, size: 20),
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(child: buildContent(provider, friends)),
          ],
        ),
      ),
    );
  }

  Widget buildContent(
    SuggestedFriendsProvider provider,
    List<SuggestedFriend> friends,
  ) {
    if (provider.isLoading && provider.friends.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (provider.errorMessage != null && provider.friends.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Could not load suggested friends'),
            TextButton(onPressed: refreshFriends, child: const Text('Retry')),
          ],
        ),
      );
    }

    if (friends.isEmpty) {
      return const Center(child: Text('No people found'));
    }

    return RefreshIndicator(
      onRefresh: refreshFriends,
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 120),
        itemCount: friends.length,
        separatorBuilder: (context, index) => const SizedBox(height: 8),
        itemBuilder: (context, index) {
          return FriendCard(friend: friends[index]);
        },
      ),
    );
  }
}

class FriendCard extends StatelessWidget {
  const FriendCard({required this.friend});

  final SuggestedFriend friend;

  Future<void> toggleFollow(BuildContext context) async {
    final success = await context.read<FollowProvider>().toggleFollow(
      friend.id,
    );
    if (success || !context.mounted) return;

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Could not update follow')));
  }

  void openProfile(BuildContext context) {
    // Your own card goes to your profile tab, not a visitor's view of it.
    if (friend.id == context.read<AuthProvider>().userId) {
      context.read<MainTabProvider>().select(MainTabProvider.profile);
      return;
    }

    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => UserProfileScreen(
          userId: friend.id,
          displayName: friend.displayName,
          userName: friend.userName,
          profileImage: friend.profileImage ?? '',
          initials: friend.initials,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final followProvider = context.watch<FollowProvider>();
    final isFollowing = followProvider.isFollowing(friend.id);
    final isLoading = followProvider.isUpdating(friend.id);
    final bio = friend.bio?.trim();

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Row(
        children: [
          Expanded(
            child: InkWell(
              borderRadius: BorderRadius.circular(10),
              onTap: () => openProfile(context),
              child: Row(
                children: [
                  UserProfileAvatar(
                    radius: 21,
                    profileImage: friend.profileImage,
                    initials: friend.initials,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          friend.displayName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 14.5,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          bio != null && bio.isNotEmpty
                              ? bio
                              : '@${friend.userName}',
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
          const SizedBox(width: 8),
          OutlinedButton(
            onPressed: isLoading ? null : () => toggleFollow(context),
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
            child: Text(isFollowing ? 'Following' : 'Follow'),
          ),
        ],
      ),
    );
  }
}
