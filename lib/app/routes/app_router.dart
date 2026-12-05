import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:flutter_basic/app/routes/app_routes.dart';
import 'package:flutter_basic/features/articles/models/article.dart';
import 'package:flutter_basic/features/articles/screens/article_detail_screen.dart';
import 'package:flutter_basic/features/auth/screens/login_screen.dart';
import 'package:flutter_basic/features/auth/screens/register_screen.dart';
import 'package:flutter_basic/features/courses/models/course.dart';
import 'package:flutter_basic/features/courses/screens/course_detail.dart';
import 'package:flutter_basic/features/home/screens/home_screen.dart';
import 'package:flutter_basic/features/posts/screens/post_create_screen.dart';
import 'package:flutter_basic/features/search/providers/search_provider.dart';
import 'package:flutter_basic/features/search/screens/search_screen.dart';
import 'package:flutter_basic/features/stories/screens/story_create_screen.dart';
import 'package:flutter_basic/features/splash/splash_screen.dart';

// Opens the correct screen for each route name.
class AppRouter {
  const AppRouter._();

  static List<Route<dynamic>> onGenerateInitialRoutes(String initialRoute) => [
    onGenerateRoute(RouteSettings(name: initialRoute)),
  ];

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case AppRoutes.splash:
        return MaterialPageRoute<void>(
          builder: (_) => const SplashScreen(),
          settings: settings,
        );
      case AppRoutes.login:
        return MaterialPageRoute<void>(
          builder: (_) => const LoginScreen(),
          settings: settings,
        );
      case AppRoutes.register:
        return MaterialPageRoute<void>(
          builder: (_) => const RegisterScreen(),
          settings: settings,
        );
      case AppRoutes.home:
        return MaterialPageRoute<void>(
          builder: (_) => const HomeScreen(),
          settings: settings,
        );
      case AppRoutes.createPost:
        return MaterialPageRoute<bool>(
          builder: (_) => const CreatePostScreen(),
          settings: settings,
        );
      case AppRoutes.createStory:
        return MaterialPageRoute<bool>(
          builder: (_) => const CreateStoryScreen(),
          settings: settings,
        );
      case AppRoutes.search:
        return MaterialPageRoute<void>(
          builder: (_) => ChangeNotifierProvider(
            create: (_) => SearchProvider(),
            child: const SearchScreen(),
          ),
          settings: settings,
        );
      case AppRoutes.courseDetail:
        final course = settings.arguments! as Course;
        // Returns true when the reader asks for My Learning after buying.
        return MaterialPageRoute<bool>(
          builder: (_) => CourseDetail(course: course),
          settings: settings,
        );
      case AppRoutes.articleDetail:
        final article = settings.arguments! as Article;
        return MaterialPageRoute<void>(
          builder: (_) => ArticleDetailScreen(article: article),
          settings: settings,
        );
      default:
        return MaterialPageRoute<void>(
          builder: (_) => const SplashScreen(),
          settings: settings,
        );
    }
  }
}
