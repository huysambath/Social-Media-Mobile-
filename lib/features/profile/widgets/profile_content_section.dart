import 'package:flutter/material.dart';
import 'package:flutter_basic/app/routes/app_routes.dart';
import 'package:flutter_basic/core/utils/date_time_utils.dart';
import 'package:flutter_basic/features/articles/data/mock_articles.dart';
import 'package:flutter_basic/features/articles/models/article.dart';
import 'package:flutter_basic/features/articles/widgets/article_card.dart';
import 'package:flutter_basic/features/auth/provider/auth_provider.dart';
import 'package:flutter_basic/features/courses/providers/enrollment_provider.dart';
import 'package:flutter_basic/features/courses/widgets/learning_course_card.dart';
import 'package:flutter_basic/features/posts/models/post.dart';
import 'package:flutter_basic/features/posts/providers/post_provider.dart';
import 'package:flutter_basic/features/posts/providers/save_provider.dart';
import 'package:flutter_basic/features/posts/widgets/shared_post_card.dart';
import 'package:flutter_basic/features/posts/widgets/user_post_card.dart';
import 'package:provider/provider.dart';

class ProfileContentSection extends StatelessWidget {
  const ProfileContentSection({
    required this.postProvider,
    required this.saveProvider,
    required this.auth,
    required this.selectedTab,
  });

  final PostProvider postProvider;
  final SaveProvider saveProvider;
  final AuthProvider auth;
  final String selectedTab;

  @override
  Widget build(BuildContext context) {
    if (selectedTab == 'Save') {
      return _buildSavedPosts();
    }

    if (selectedTab == 'Course') {
      return _buildEnrolledCourses(context);
    }

    if (selectedTab == 'Articles') {
      return _buildArticles(context);
    }

    final allPosts = postProvider.posts;
    final myShares = postProvider.shares.where((share) {
      return share.userId == auth.userId;
    }).toList();

    if (postProvider.isLoading && allPosts.isEmpty) {
      return const _ProfileLoadingIndicator();
    }

    if (postProvider.errorMessage != null && allPosts.isEmpty) {
      return const _ProfileMessage(text: 'Could not load your posts.');
    }

    final posts = <Post>[];
    for (final post in allPosts) {
      if (_isOwnPost(post)) posts.add(post);
    }

    if (posts.isEmpty && (selectedTab != 'All' || myShares.isEmpty)) {
      return const _ProfileMessage(text: 'No posts yet.');
    }

    if (selectedTab == 'Post') {
      return _PostList(posts: posts);
    }

    final timeline =
        <_ProfileTimelineItem>[
          for (final post in posts)
            _ProfileTimelineItem(
              id: post.id,
              createdAt: post.createdAt,
              child: UserPostCard(post: post, horizontalPadding: 0),
            ),
          for (final share in myShares)
            _ProfileTimelineItem(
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

  // The courses bought through checkout, newest purchase last.
  Widget _buildEnrolledCourses(BuildContext context) {
    final enrollment = context.watch<EnrollmentProvider>();
    final courses = enrollment.enrolledCourses;

    if (courses.isEmpty) {
      return const _ProfileMessage(text: 'No courses yet.');
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var index = 0; index < courses.length; index++) ...[
          if (index > 0) const SizedBox(height: 14),
          LearningCourseCard(
            course: courses[index],
            progress: enrollment.progressFor(courses[index]),
            color: enrollment.colorForIndex(index),
            onContinue: () => Navigator.pushNamed(
              context,
              AppRoutes.courseDetail,
              arguments: courses[index],
            ),
          ),
        ],
      ],
    );
  }

  // Mock articles are matched on the author name they were written with.
  List<Article> get _myArticles {
    final name = auth.displayName.trim().toLowerCase();

    return mockArticles.where((article) {
      return article.authorName.trim().toLowerCase() == name;
    }).toList();
  }

  Widget _buildArticles(BuildContext context) {
    final articles = _myArticles;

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

  Widget _buildSavedPosts() {
    if (saveProvider.isLoading && saveProvider.savedPosts.isEmpty) {
      return const _ProfileLoadingIndicator();
    }

    if (saveProvider.errorMessage != null && saveProvider.savedPosts.isEmpty) {
      return const _ProfileMessage(text: 'Could not load saved posts.');
    }

    if (saveProvider.savedPosts.isEmpty) {
      return const _ProfileMessage(text: 'No saved posts yet.');
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final savedPost in saveProvider.savedPosts) ...[
          UserPostCard(post: savedPost.post, horizontalPadding: 0),
          const SizedBox(height: 16),
        ],
      ],
    );
  }

  bool _isOwnPost(Post post) {
    if (auth.userId != null) {
      return post.userId == auth.userId;
    }

    final currentUserName = auth.userName?.trim();
    if (currentUserName == null || currentUserName.isEmpty) {
      return false;
    }

    return post.userName.trim() == currentUserName;
  }
}

class ProfileContentTabs extends StatelessWidget {
  const ProfileContentTabs({
    required this.selectedTab,
    required this.onChanged,
  });

  final String selectedTab;
  final ValueChanged<String> onChanged;

  static const tabs = ['All', 'Post', 'Save', 'Course', 'Articles'];

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 48,
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Color(0xFFE5E7EB))),
      ),
      child: Row(
        children: [
          for (final tab in tabs)
            Expanded(
              child: _ProfileContentTabButton(
                label: tab,
                isSelected: selectedTab == tab,
                onTap: () => onChanged(tab),
              ),
            ),
        ],
      ),
    );
  }
}

class _ProfileContentTabButton extends StatelessWidget {
  const _ProfileContentTabButton({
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

class _PostList extends StatelessWidget {
  const _PostList({required this.posts});

  final List<Post> posts;

  @override
  Widget build(BuildContext context) {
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
}

class _ProfileLoadingIndicator extends StatelessWidget {
  const _ProfileLoadingIndicator();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 24),
      child: Center(child: CircularProgressIndicator()),
    );
  }
}

class _ProfileMessage extends StatelessWidget {
  const _ProfileMessage({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x080F172A),
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Text(
        text,
        style: const TextStyle(
          color: Color(0xFF64748B),
          fontSize: 15,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _ProfileTimelineItem {
  const _ProfileTimelineItem({
    required this.id,
    required this.createdAt,
    required this.child,
  });

  final int id;
  final DateTime? createdAt;
  final Widget child;
}
