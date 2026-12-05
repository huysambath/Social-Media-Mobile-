import 'package:flutter/material.dart';
import 'package:flutter_basic/app/app.dart';
import 'package:flutter_basic/features/auth/provider/auth_provider.dart';
import 'package:flutter_basic/features/courses/providers/enrollment_provider.dart';
import 'package:flutter_basic/features/friends/providers/follow_provider.dart';
import 'package:flutter_basic/features/home/providers/main_tab_provider.dart';
import 'package:flutter_basic/features/music/providers/music_player_provider.dart';
import 'package:flutter_basic/features/notifications/providers/notification_provider.dart';
import 'package:flutter_basic/features/posts/providers/post_provider.dart';
import 'package:flutter_basic/features/posts/providers/save_provider.dart';
import 'package:flutter_basic/features/stories/providers/story_provider.dart';
import 'package:flutter_basic/features/friends/providers/suggested_friends_provider.dart';
import 'package:flutter_basic/features/posts/providers/video_playback_provider.dart';
import 'package:provider/provider.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => PostProvider()),
        ChangeNotifierProvider(create: (_) => SaveProvider()),
        ChangeNotifierProvider(create: (_) => StoryProvider()),
        ChangeNotifierProvider(create: (_) => FollowProvider()),
        ChangeNotifierProvider(create: (_) => SuggestedFriendsProvider()),
        ChangeNotifierProvider(create: (_) => VideoPlaybackProvider()),
        ChangeNotifierProvider(create: (_) => EnrollmentProvider()),
        ChangeNotifierProvider(create: (_) => MainTabProvider()),
        ChangeNotifierProvider(create: (_) => MusicPlayerProvider()),
        ChangeNotifierProvider(create: (_) => NotificationProvider()),
      ],
      child: const KaifinApp(),
    ),
  );
}
