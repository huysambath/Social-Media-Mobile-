import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

import 'package:flutter_basic/app/routes/app_routes.dart';
import 'package:flutter_basic/features/auth/provider/auth_provider.dart';
import 'package:flutter_basic/core/utils/date_time_utils.dart';
import 'package:flutter_basic/features/notifications/screens/notification_screen.dart';
import 'package:flutter_basic/features/posts/models/post.dart';
import 'package:flutter_basic/features/posts/models/post_share.dart';
import 'package:flutter_basic/features/stories/models/story.dart';
import 'package:flutter_basic/features/friends/providers/follow_provider.dart';
import 'package:flutter_basic/features/posts/providers/post_provider.dart';
import 'package:flutter_basic/features/stories/providers/story_provider.dart';
import 'package:flutter_basic/features/stories/screens/story_viewer_screen.dart';
import 'package:flutter_basic/features/feed/widgets/create_post_box.dart';
import 'package:flutter_basic/features/posts/widgets/shared_post_card.dart';
import 'package:flutter_basic/features/posts/widgets/user_post_card.dart';
import 'package:flutter_basic/features/stories/widgets/story_strip.dart';

class HomeTab extends StatefulWidget {
  const HomeTab();

  @override
  State<HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<HomeTab> {
  Future<void> _refreshHome() async {
    final refreshRequests = <Future<void>>[
      context.read<PostProvider>().refreshFeed(),
      context.read<StoryProvider>().refreshStories(),
    ];
    final userId = context.read<AuthProvider>().userId;
    if (userId != null) {
      refreshRequests.add(context.read<FollowProvider>().loadFollows(userId));
    }

    await Future.wait(refreshRequests);
  }

  void _openCreatePostScreen() {
    Navigator.of(context).pushNamed<bool>(AppRoutes.createPost);
  }

  void _openCreateStoryScreen() {
    Navigator.of(context).pushNamed<bool>(AppRoutes.createStory);
  }

  void _openStory(Story selectedStory, List<Story> allStories) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => StoryViewerScreen(
          stories: allStories,
          initialStoryId: selectedStory.id,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final postProvider = context.watch<PostProvider>();
    final storyProvider = context.watch<StoryProvider>();
    final currentUserId = context.watch<AuthProvider>().userId;
    final currentUserStories = <Story>[];
    final otherUserStories = <Story>[];

    for (final story in storyProvider.stories) {
      if (story.userId == currentUserId) {
        currentUserStories.add(story);
      } else {
        otherUserStories.add(story);
      }
    }

    final otherUsersForStoryStrip = <Story>[];
    for (final story in storyProvider.usersWithStories) {
      if (story.userId != currentUserId) {
        otherUsersForStoryStrip.add(story);
      }
    }

    // The viewer keeps moving through this list, so it gets every story in
    // the strip: your own first, then the other users.
    final storiesForViewer = <Story>[
      ...currentUserStories,
      ...otherUserStories,
    ];

    // The ring stays active until every one of your own stories has been
    // opened, same as it does for everyone else's.
    final yourStoriesAllSeen =
        currentUserStories.isNotEmpty &&
        currentUserStories.every(
          (story) => storyProvider.isStorySeenLocally(story.id),
        );

    return ColoredBox(
      color: Colors.white,
      child: RefreshIndicator(
        onRefresh: _refreshHome,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const _HomeFeedAppBar(),

              StoryStrip(
                hasYourStory: currentUserStories.isNotEmpty,
                yourStoriesAllSeen: yourStoriesAllSeen,
                stories: otherUsersForStoryStrip,
                isLoading: storyProvider.isLoading,
                errorMessage: storyProvider.errorMessage,
                onRetry: storyProvider.refreshStories,
                onAddStory: _openCreateStoryScreen,
                onYourStoryTap: currentUserStories.isEmpty
                    ? _openCreateStoryScreen
                    : () => _openStory(
                        currentUserStories.first,
                        storiesForViewer,
                      ),
                onStoryTap: (story) => _openStory(story, storiesForViewer),
              ),
              const SizedBox(height: 8),

              CreatePostBox(onTap: _openCreatePostScreen),
              const SizedBox(height: 10),

              _PostList(postProvider: postProvider),
            ],
          ),
        ),
      ),
    );
  }
}

class _HomeFeedAppBar extends StatelessWidget {
  const _HomeFeedAppBar();

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Container(
        height: 56,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        color: Colors.white,
        child: Row(
          children: [
            Image.asset('assets/images/kaifin_logo.png', height: 32),
            const SizedBox(width: 8),
            const Text(
              'KaiFin',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 20,
                color: Colors.black,
              ),
            ),
            const Spacer(),
            IconButton(
              icon: const Icon(LucideIcons.search, color: Colors.black87),
              onPressed: () =>
                  Navigator.of(context).pushNamed(AppRoutes.search),
            ),
            const NotificationBell(),
            IconButton(
              icon: const Icon(
                LucideIcons.messageCircle,
                color: Colors.black87,
              ),
              onPressed: () {},
            ),
          ],
        ),
      ),
    );
  }
}

class _PostList extends StatelessWidget {
  const _PostList({required this.postProvider});

  final PostProvider postProvider;

  @override
  Widget build(BuildContext context) {
    final posts = postProvider.posts;
    final shares = postProvider.shares;
    final feedItems = [
      for (final post in posts) _HomeFeedItem.post(post),
      for (final share in shares) _HomeFeedItem.share(share),
    ]..sort(_newestFeedItemFirst);

    if (postProvider.isLoading && feedItems.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(24),
        child: Center(child: CircularProgressIndicator()),
      );
    }

    if (postProvider.errorMessage != null && feedItems.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Text(
          'Failed to load posts: ${postProvider.errorMessage}',
          style: const TextStyle(color: Colors.red),
        ),
      );
    }

    if (feedItems.isEmpty) return const _EmptyPostMessage();

    return Column(
      children: [
        for (final item in feedItems)
          Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: item.share == null
                ? UserPostCard(post: item.post!)
                : SharedPostCard(share: item.share!),
          ),
      ],
    );
  }
}

// A Home row contains either a normal post or a shared post.
class _HomeFeedItem {
  const _HomeFeedItem.post(Post value) : post = value, share = null;

  const _HomeFeedItem.share(PostShare value) : post = null, share = value;

  final Post? post;
  final PostShare? share;

  DateTime? get createdAt => share?.createdAt ?? post?.createdAt;
  int get id => share?.id ?? post?.id ?? 0;
}

int _newestFeedItemFirst(_HomeFeedItem first, _HomeFeedItem second) {
  return compareNewestFirst(
    firstDate: first.createdAt,
    secondDate: second.createdAt,
    firstId: first.id,
    secondId: second.id,
  );
}

class _EmptyPostMessage extends StatelessWidget {
  const _EmptyPostMessage();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      child: Text(
        'No posts found.',
        style: TextStyle(
          color: Color(0xFF6B7280),
          fontSize: 16,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}
