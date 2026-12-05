import 'package:flutter/material.dart';
import 'package:flutter_basic/features/auth/provider/auth_provider.dart';
import 'package:flutter_basic/features/friends/providers/follow_provider.dart';
import 'package:flutter_basic/features/posts/providers/save_provider.dart';
import 'package:provider/provider.dart';

import 'package:flutter_basic/features/posts/providers/post_provider.dart';
import 'package:flutter_basic/features/stories/providers/story_provider.dart';
import 'package:flutter_basic/features/posts/providers/video_playback_provider.dart';
import 'package:flutter_basic/features/music/screens/music_screen.dart';
import 'package:flutter_basic/features/notifications/providers/notification_provider.dart';
import 'package:flutter_basic/features/profile/screens/profile_tab.dart';

import 'package:flutter_basic/features/home/providers/main_tab_provider.dart';
import 'package:flutter_basic/features/home/widgets/app_bottom_nav_bar.dart';
import 'package:flutter_basic/features/settings/widgets/menu_drawer.dart';
import 'package:flutter_basic/features/feed/screens/home_tab.dart';
import 'package:flutter_basic/features/articles/screens/article_tab.dart';
import 'package:flutter_basic/features/courses/screens/course_tab.dart';
import 'package:flutter_basic/features/friends/screens/suggested_friends_tab.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen();

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int? _followsLoadedForUserId;

  static const _pages = [
    HomeTab(),
    SuggestedFriendsTab(),
    CourseTab(),
    ArticleTab(),
    MusicScreen(),
    ProfileTab(),
  ];

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      context.read<PostProvider>().loadFeed();
      context.read<SaveProvider>().loadSavedPosts();
      context.read<StoryProvider>().loadStories();
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    final userId = context.watch<AuthProvider>().userId;
    if (userId == null) {
      _followsLoadedForUserId = null;
      return;
    }

    if (_followsLoadedForUserId == userId) return;
    _followsLoadedForUserId = userId;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (context.read<AuthProvider>().userId != userId) return;

      context.read<FollowProvider>().loadFollows(userId);
      // The bell badge needs a count before the list is ever opened.
      context.read<NotificationProvider>().refreshUnreadCount();
    });
  }

  // Moving tab also stops any video the old tab was playing.
  void _selectTab(int index) {
    if (index == context.read<MainTabProvider>().index) return;

    context.read<VideoPlaybackProvider>().clearVisibility();
    context.read<MainTabProvider>().select(index);
  }

  @override
  Widget build(BuildContext context) {
    final selectedIndex = context.watch<MainTabProvider>().index;

    return Scaffold(
      backgroundColor: const Color(0xFFF7FAFF),
      extendBody: true,
      drawer: MenuDrawer(onSelectTab: _selectTab),
      body: IndexedStack(
        index: selectedIndex,
        children: [
          for (var index = 0; index < _pages.length; index++)
            TickerMode(enabled: index == selectedIndex, child: _pages[index]),
        ],
      ),
      bottomNavigationBar: AppBottomNavBar(
        selectedIndex: selectedIndex,
        onItemSelected: _selectTab,
      ),
    );
  }
}
