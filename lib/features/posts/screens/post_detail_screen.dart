import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

import 'package:flutter_basic/features/posts/models/post.dart';
import 'package:flutter_basic/features/posts/providers/post_provider.dart';
import 'package:flutter_basic/features/posts/widgets/user_post_card.dart';

/// Opened from outside the feed (a notification, a search result, ...) with
/// only a postId in hand. Reuses the same card the feed renders, so liking,
/// commenting and sharing here behave exactly as they do in the feed.
class PostDetailScreen extends StatefulWidget {
  const PostDetailScreen({required this.postId});

  final int postId;

  @override
  State<PostDetailScreen> createState() => _PostDetailScreenState();
}

class _PostDetailScreenState extends State<PostDetailScreen> {
  Post? _post;
  bool _isLoading = true;
  bool _notFound = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    final post = await context.read<PostProvider>().fetchAndTrackPost(
      widget.postId,
    );
    if (!mounted) return;

    setState(() {
      _post = post;
      _notFound = post == null;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    // Keeps showing the live tracked post (likes/comments update in place)
    // once it has loaded, instead of the snapshot taken at load time.
    final trackedPost = _post == null
        ? null
        : context.watch<PostProvider>().getPostById(_post!.id) ?? _post;

    return Scaffold(
      backgroundColor: const Color(0xFFF7FAFF),
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: const Text(
          'Post',
          style: TextStyle(
            color: Color(0xFF0F172A),
            fontSize: 18,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
      body: _buildBody(trackedPost),
    );
  }

  Widget _buildBody(Post? post) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_notFound || post == null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(LucideIcons.fileX, size: 44, color: Color(0xFF94A3B8)),
            const SizedBox(height: 14),
            const Text(
              'This post is no longer available.',
              style: TextStyle(
                color: Color(0xFF475569),
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: UserPostCard(post: post),
    );
  }
}
