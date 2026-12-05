import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

import 'package:flutter_basic/app/routes/app_routes.dart';
import 'package:flutter_basic/core/constants/api_constants.dart';
import 'package:flutter_basic/core/utils/date_time_utils.dart';
import 'package:flutter_basic/core/widgets/logged_in_user_avatar.dart';
import 'package:flutter_basic/features/articles/data/mock_articles.dart';
import 'package:flutter_basic/features/articles/models/article.dart';
import 'package:flutter_basic/features/articles/widgets/article_card.dart';
import 'package:flutter_basic/features/auth/models/user_profile.dart';
import 'package:flutter_basic/features/auth/provider/auth_provider.dart';
import 'package:flutter_basic/features/friends/providers/follow_provider.dart';
import 'package:flutter_basic/features/friends/screens/follow_list_screen.dart';
import 'package:flutter_basic/features/friends/services/follow_service.dart';
import 'package:flutter_basic/features/posts/models/post.dart';
import 'package:flutter_basic/features/posts/models/post_share.dart';
import 'package:flutter_basic/features/posts/providers/post_provider.dart';
import 'package:flutter_basic/features/posts/widgets/shared_post_card.dart';
import 'package:flutter_basic/features/posts/widgets/user_post_card.dart';
import 'package:flutter_basic/features/profile/services/user_service.dart';

/// Someone else's profile, laid out like the web version: cover, avatar,
/// name with the follow actions beside it, bio, counts, then the tabs.
class UserProfileScreen extends StatefulWidget {
  const UserProfileScreen({
    required this.userId,
    required this.displayName,
    required this.userName,
    required this.profileImage,
    required this.initials,
  });

  final int userId;
  final String displayName;
  final String userName;
  final String profileImage;
  final String initials;

  @override
  State<UserProfileScreen> createState() => _UserProfileScreenState();
}

class _UserProfileScreenState extends State<UserProfileScreen> {
  static const tabs = ['All', 'Post', 'Course', 'Articles'];

  final userService = UserService();
  final followService = FollowService();

  UserProfile? profile;
  bool isLoadingProfile = true;

  int followerCount = 0;
  int followingCount = 0;

  /// True when this user already follows the reader, which turns the
  /// button into "Follow back".
  bool followsMe = false;

  String selectedTab = 'All';

  @override
  void initState() {
    super.initState();

    loadProfile();
    loadFollowCounts();
  }

  Future<void> loadProfile() async {
    try {
      final result = await userService.fetchUser(widget.userId);
      if (!mounted) return;

      setState(() {
        profile = result;
        isLoadingProfile = false;
      });
    } catch (_) {
      if (!mounted) return;

      setState(() => isLoadingProfile = false);
    }
  }

  Future<void> loadFollowCounts() async {
    final myUserId = context.read<AuthProvider>().userId;

    try {
      final followers = await followService.getFollowers(widget.userId);
      final following = await followService.getFollowing(widget.userId);
      if (!mounted) return;

      setState(() {
        followerCount = followers.total;
        followingCount = following.total;
        // "Follows me" means I'm in *their* following list, not their
        // follower list — that second one is just whether I follow them.
        followsMe =
            myUserId != null &&
            following.users.any((user) => user.id == myUserId);
      });
    } catch (_) {
      // Counts stay at zero when the request fails.
    }
  }

  String get bio => profile?.bio?.trim() ?? '';

  String get userName {
    final fromApi = profile?.userName?.trim() ?? '';
    if (fromApi.isNotEmpty) return fromApi;

    return widget.userName.trim();
  }

  String get profileImage {
    final fromApi = profile?.profileImage?.trim() ?? '';
    if (fromApi.isNotEmpty) return fromApi;

    return widget.profileImage;
  }

  // Their posts, taken from the feed the app already loaded.
  List<Post> get userPosts {
    return context.watch<PostProvider>().posts.where((post) {
      return post.userId == widget.userId;
    }).toList();
  }

  List<PostShare> get userShares {
    return context.watch<PostProvider>().shares.where((share) {
      return share.userId == widget.userId;
    }).toList();
  }

  // Mock articles are matched on the author name they were written with.
  List<Article> get userArticles {
    final name = widget.displayName.trim().toLowerCase();

    return mockArticles.where((article) {
      return article.authorName.trim().toLowerCase() == name;
    }).toList();
  }

  Future<void> toggleFollow() async {
    final followProvider = context.read<FollowProvider>();
    final success = await followProvider.toggleFollow(widget.userId);

    if (!mounted) return;

    if (!success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          behavior: SnackBarBehavior.floating,
          content: Text('Could not update follow. Please try again.'),
        ),
      );
      return;
    }

    // The follower count on screen belongs to this user, so move it too.
    setState(() {
      if (followProvider.isFollowing(widget.userId)) {
        followerCount++;
      } else if (followerCount > 0) {
        followerCount--;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final isMyProfile = context.watch<AuthProvider>().userId == widget.userId;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 40),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              buildHeader(),
              const SizedBox(height: 14),
              buildNameAndActions(isMyProfile: isMyProfile),
              const SizedBox(height: 12),
              buildBio(),
              const SizedBox(height: 14),
              buildStats(),
              const SizedBox(height: 18),
              buildTabs(),
              const SizedBox(height: 16),
              buildTabContent(),
            ],
          ),
        ),
      ),
    );
  }

  // Cover photo with the avatar sitting over it.
  Widget buildHeader() {
    final coverUrl = ApiConstants.mediaUrl(profile?.coverUrl ?? '');

    return SizedBox(
      height: 220,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(18),
            child: SizedBox(
              height: 180,
              width: double.infinity,
              child: coverUrl.isEmpty
                  ? Image.asset('assets/images/water.png', fit: BoxFit.cover)
                  : Image.network(
                      coverUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Image.asset(
                          'assets/images/water.png',
                          fit: BoxFit.cover,
                        );
                      },
                    ),
            ),
          ),
          const Positioned(left: 8, top: 8, child: _CoverBackButton()),
          Positioned(
            left: 10,
            top: 120,
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
              ),
              child: UserProfileAvatar(
                radius: 46,
                profileImage: profileImage,
                initials: widget.initials,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget buildNameAndActions({required bool isMyProfile}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.displayName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Color(0xFF111827),
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                userName.isEmpty ? '@user' : '@$userName',
                style: const TextStyle(
                  color: Color(0xFF6B7280),
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        // Nothing to do on your own profile, so the actions stay off.
        if (!isMyProfile) ...[
          const SizedBox(width: 10),
          buildFollowButton(),
          const SizedBox(width: 8),
          const _CircleActionButton(
            icon: LucideIcons.messageCircle,
            tooltip: 'Send a message',
          ),
        ],
      ],
    );
  }

  // Follow, Follow back, or Unfollow, depending on both directions.
  Widget buildFollowButton() {
    final followProvider = context.watch<FollowProvider>();
    final isFollowing = followProvider.isFollowing(widget.userId);
    final isUpdating = followProvider.isUpdating(widget.userId);

    final label = isFollowing
        ? 'Following'
        : (followsMe ? 'Follow back' : 'Follow');

    if (isFollowing) {
      return OutlinedButton(
        onPressed: isUpdating ? null : toggleFollow,
        style: OutlinedButton.styleFrom(
          foregroundColor: const Color(0xFF334155),
          side: const BorderSide(color: Color(0xFFCBD5E1)),
          minimumSize: const Size(96, 38),
          padding: const EdgeInsets.symmetric(horizontal: 14),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
        ),
        child: Text(label),
      );
    }

    return FilledButton.icon(
      onPressed: isUpdating ? null : toggleFollow,
      style: FilledButton.styleFrom(
        backgroundColor: const Color(0xFF2563EB),
        foregroundColor: Colors.white,
        minimumSize: const Size(96, 38),
        padding: const EdgeInsets.symmetric(horizontal: 14),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
      ),
      icon: const Icon(LucideIcons.userPlus, size: 16),
      label: Text(label),
    );
  }

  Widget buildBio() {
    if (isLoadingProfile) {
      return const Text(
        'Loading profile…',
        style: TextStyle(
          color: Color(0xFF94A3B8),
          fontSize: 15,
          fontWeight: FontWeight.w500,
        ),
      );
    }

    return Text(
      bio.isEmpty ? 'This person has not added a bio yet.' : bio,
      style: TextStyle(
        color: bio.isEmpty ? const Color(0xFF64748B) : const Color(0xFF111827),
        fontSize: 16,
        height: 1.35,
        fontWeight: FontWeight.w500,
      ),
    );
  }

  Widget buildStats() {
    return Row(
      children: [
        GestureDetector(
          onTap: () => openFollowList(FollowListMode.following),
          child: _StatText(
            value: _formatCount(followingCount),
            label: 'Following',
          ),
        ),
        const SizedBox(width: 22),
        GestureDetector(
          onTap: () => openFollowList(FollowListMode.followers),
          child: _StatText(
            value: _formatCount(followerCount),
            label: 'Followers',
          ),
        ),
      ],
    );
  }

  void openFollowList(FollowListMode mode) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => FollowListScreen(
          userId: widget.userId,
          displayName: widget.displayName,
          initialMode: mode,
        ),
      ),
    );
  }

  // All / Post / Course / Articles. Save stays off another person's profile.
  Widget buildTabs() {
    return Container(
      height: 48,
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Color(0xFFE5E7EB))),
      ),
      child: Row(
        children: [
          for (final tab in tabs)
            Expanded(
              child: _ProfileTabButton(
                label: tab,
                isSelected: selectedTab == tab,
                onTap: () => setState(() => selectedTab = tab),
              ),
            ),
        ],
      ),
    );
  }

  Widget buildTabContent() {
    if (selectedTab == 'Course') {
      return const _ProfileMessage(text: 'No courses yet.');
    }

    if (selectedTab == 'Articles') {
      final articles = userArticles;

      if (articles.isEmpty) {
        return const _ProfileMessage(text: 'No articles yet.');
      }

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final article in articles) ...[
            ArticleCard(
              article: article,
              onPressed: () => Navigator.pushNamed(
                context,
                AppRoutes.articleDetail,
                arguments: article,
              ),
            ),
            const SizedBox(height: 12),
          ],
        ],
      );
    }

    final posts = userPosts;

    if (selectedTab == 'Post') {
      if (posts.isEmpty) return const _ProfileMessage(text: 'No posts yet.');

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final post in posts) ...[
            UserPostCard(post: post, horizontalPadding: 0),
            const SizedBox(height: 16),
          ],
        ],
      );
    }

    // All: their posts and their shares, newest first.
    final shares = userShares;

    if (posts.isEmpty && shares.isEmpty) {
      return const _ProfileMessage(text: 'No posts yet.');
    }

    final timeline =
        <_TimelineItem>[
          for (final post in posts)
            _TimelineItem(
              id: post.id,
              createdAt: post.createdAt,
              child: UserPostCard(post: post, horizontalPadding: 0),
            ),
          for (final share in shares)
            _TimelineItem(
              id: share.id,
              createdAt: share.createdAt,
              child: SharedPostCard(share: share, horizontalPadding: 0),
            ),
        ]..sort((first, second) {
          return compareNewestFirst(
            firstDate: first.createdAt,
            secondDate: second.createdAt,
            firstId: first.id,
            secondId: second.id,
          );
        });

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final item in timeline) ...[
          item.child,
          const SizedBox(height: 16),
        ],
      ],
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

class _TimelineItem {
  const _TimelineItem({
    required this.id,
    required this.createdAt,
    required this.child,
  });

  final int id;
  final DateTime? createdAt;
  final Widget child;
}

/// Sits over the cover photo, so the screen needs no app bar.
class _CoverBackButton extends StatelessWidget {
  const _CoverBackButton();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 42,
      height: 42,
      child: IconButton(
        tooltip: 'Back',
        padding: EdgeInsets.zero,
        onPressed: () => Navigator.pop(context),
        icon: const Icon(
          Icons.arrow_back_ios_new_rounded,
          color: Colors.white,
          size: 22,
          shadows: [
            Shadow(color: Color(0x99000000), blurRadius: 8),
            Shadow(color: Color(0x4D000000), blurRadius: 16),
          ],
        ),
      ),
    );
  }
}

class _CircleActionButton extends StatelessWidget {
  const _CircleActionButton({required this.icon, required this.tooltip});

  final IconData icon;
  final String tooltip;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 38,
      height: 38,
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        border: Border.all(color: const Color(0xFFE5E7EB)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: IconButton(
        tooltip: tooltip,
        onPressed: () {},
        padding: EdgeInsets.zero,
        icon: Icon(icon, color: const Color(0xFF111827), size: 20),
      ),
    );
  }
}

class _ProfileTabButton extends StatelessWidget {
  const _ProfileTabButton({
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
      child: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Expanded(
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
          AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            height: 2,
            width: isSelected ? 44 : 0,
            decoration: BoxDecoration(
              color: const Color(0xFF111827),
              borderRadius: BorderRadius.circular(999),
            ),
          ),
        ],
      ),
    );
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

class _ProfileMessage extends StatelessWidget {
  const _ProfileMessage({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 40),
      child: Center(
        child: Text(
          text,
          style: const TextStyle(color: Color(0xFF6B7280), fontSize: 15),
        ),
      ),
    );
  }
}
