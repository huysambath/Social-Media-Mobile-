import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

import 'package:flutter_basic/features/auth/provider/auth_provider.dart';
import 'package:flutter_basic/features/friends/models/suggested_friend.dart';
import 'package:flutter_basic/features/friends/providers/follow_provider.dart';
import 'package:flutter_basic/features/home/providers/main_tab_provider.dart';
import 'package:flutter_basic/features/posts/models/post.dart';
import 'package:flutter_basic/features/posts/providers/post_provider.dart';
import 'package:flutter_basic/features/posts/widgets/user_post_card.dart';
import 'package:flutter_basic/features/profile/screens/user_profile_screen.dart';
import 'package:flutter_basic/features/search/providers/search_provider.dart';
import 'package:flutter_basic/core/widgets/logged_in_user_avatar.dart';

/// Search: one text field, results for both people and posts underneath.
class SearchScreen extends StatefulWidget {
  const SearchScreen();

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _controller = TextEditingController();
  final _focusNode = FocusNode();
  List<Post> _trackedPostIds = [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _focusNode.requestFocus();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _onChanged(String value) {
    context.read<SearchProvider>().onQueryChanged(value);
  }

  void _clear() {
    _controller.clear();
    context.read<SearchProvider>().clear();
    _focusNode.requestFocus();
  }

  // Search-result posts aren't part of the main feed, so fold them into
  // PostProvider once per fresh result set to make like/comment work.
  void _trackPosts(List<Post> posts) {
    if (posts.isEmpty) return;
    if (_trackedPostIds.length == posts.length &&
        _trackedPostIds.every((post) => posts.any((p) => p.id == post.id))) {
      return;
    }

    _trackedPostIds = posts;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<PostProvider>().ensureTracked(posts);
    });
  }

  @override
  Widget build(BuildContext context) {
    final search = context.watch<SearchProvider>();
    _trackPosts(search.posts);

    return Scaffold(
      backgroundColor: const Color(0xFFF7FAFF),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _SearchBar(
              controller: _controller,
              focusNode: _focusNode,
              onChanged: _onChanged,
              onClear: _clear,
              onBack: () => Navigator.of(context).pop(),
            ),
            Expanded(child: _buildBody(search)),
          ],
        ),
      ),
    );
  }

  Widget _buildBody(SearchProvider search) {
    if (!search.hasSearched) {
      return const _SearchPrompt();
    }

    if (search.isLoading && search.users.isEmpty && search.posts.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (search.errorMessage != null &&
        search.users.isEmpty &&
        search.posts.isEmpty) {
      return const _SearchMessage(text: 'Could not load search results.');
    }

    if (search.users.isEmpty && search.posts.isEmpty) {
      return _SearchMessage(text: 'No results for "${search.query.trim()}"');
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
      children: [
        if (search.users.isNotEmpty) ...[
          const _SectionLabel(text: 'People'),
          const SizedBox(height: 10),
          for (final user in search.users) ...[
            _SearchUserRow(user: user),
            const SizedBox(height: 8),
          ],
          const SizedBox(height: 12),
        ],
        if (search.posts.isNotEmpty) ...[
          const _SectionLabel(text: 'Posts'),
          const SizedBox(height: 10),
          for (final post in search.posts) ...[
            UserPostCard(post: post, horizontalPadding: 0),
            const SizedBox(height: 14),
          ],
        ],
      ],
    );
  }
}

class _SearchBar extends StatelessWidget {
  const _SearchBar({
    required this.controller,
    required this.focusNode,
    required this.onChanged,
    required this.onClear,
    required this.onBack,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 8, 16, 12),
      child: Row(
        children: [
          IconButton(
            tooltip: 'Back',
            onPressed: onBack,
            icon: const Icon(LucideIcons.arrowLeft, color: Color(0xFF1D2433)),
          ),
          Expanded(
            child: SizedBox(
              height: 44,
              child: TextField(
                controller: controller,
                focusNode: focusNode,
                onChanged: onChanged,
                textInputAction: TextInputAction.search,
                style: const TextStyle(
                  color: Color(0xFF1D2433),
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
                decoration: InputDecoration(
                  hintText: 'Search people and posts...',
                  hintStyle: const TextStyle(
                    color: Color(0xFF98A2B3),
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                  ),
                  prefixIcon: const Icon(
                    LucideIcons.search,
                    color: Color(0xFF98A2B3),
                    size: 18,
                  ),
                  suffixIcon: controller.text.isEmpty
                      ? null
                      : IconButton(
                          icon: const Icon(
                            LucideIcons.x,
                            size: 16,
                            color: Color(0xFF98A2B3),
                          ),
                          onPressed: onClear,
                        ),
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding: const EdgeInsets.symmetric(vertical: 12),
                  border: _border(),
                  enabledBorder: _border(),
                  focusedBorder: _border(
                    color: const Color(0xFF2563EB),
                    width: 1.4,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  OutlineInputBorder _border({
    Color color = const Color(0xFFE2E8F0),
    double width = 1.2,
  }) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: color, width: width),
    );
  }
}

class _SearchPrompt extends StatelessWidget {
  const _SearchPrompt();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: const Color(0xFFEFF4FF),
              borderRadius: BorderRadius.circular(18),
            ),
            child: const Icon(
              LucideIcons.search,
              color: Color(0xFF2563EB),
              size: 28,
            ),
          ),
          const SizedBox(height: 14),
          const Text(
            'Search for people and posts',
            style: TextStyle(
              color: Color(0xFF0F172A),
              fontSize: 16,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Try a name, username, or keyword.',
            style: TextStyle(color: Color(0xFF6B7280), fontSize: 13.5),
          ),
        ],
      ),
    );
  }
}

class _SearchMessage extends StatelessWidget {
  const _SearchMessage({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Text(
          text,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: Color(0xFF6B7280),
            fontSize: 14.5,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        color: Color(0xFF0F172A),
        fontSize: 15,
        fontWeight: FontWeight.w900,
      ),
    );
  }
}

class _SearchUserRow extends StatelessWidget {
  const _SearchUserRow({required this.user});

  final SuggestedFriend user;

  Future<void> _toggleFollow(BuildContext context) async {
    final success = await context.read<FollowProvider>().toggleFollow(user.id);
    if (success || !context.mounted) return;

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Could not update follow')));
  }

  void _openProfile(BuildContext context) {
    // Your own row goes to your profile tab, not a visitor's view of it.
    if (user.id == context.read<AuthProvider>().userId) {
      Navigator.of(context).popUntil((route) => route.isFirst);
      context.read<MainTabProvider>().select(MainTabProvider.profile);
      return;
    }

    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => UserProfileScreen(
          userId: user.id,
          displayName: user.displayName,
          userName: user.userName,
          profileImage: user.profileImage ?? '',
          initials: user.initials,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final followProvider = context.watch<FollowProvider>();
    final isOwnRow = user.id == context.watch<AuthProvider>().userId;
    final isFollowing = followProvider.isFollowing(user.id);
    final isLoading = followProvider.isUpdating(user.id);
    final bio = user.bio?.trim();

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
              onTap: () => _openProfile(context),
              child: Row(
                children: [
                  UserProfileAvatar(
                    radius: 21,
                    profileImage: user.profileImage,
                    initials: user.initials,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          user.displayName,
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
                              : '@${user.userName}',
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
          if (!isOwnRow) ...[
            const SizedBox(width: 8),
            OutlinedButton(
              onPressed: isLoading ? null : () => _toggleFollow(context),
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
        ],
      ),
    );
  }
}
