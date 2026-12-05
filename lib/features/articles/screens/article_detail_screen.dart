import 'package:flutter/material.dart';
import 'package:flutter_basic/features/articles/models/article.dart';
import 'package:flutter_basic/features/articles/widgets/detail/article_comments_card.dart';
import 'package:flutter_basic/features/articles/widgets/detail/article_detail_card.dart';
import 'package:flutter_basic/features/articles/widgets/detail/article_detail_hero.dart';
import 'package:flutter_basic/features/articles/widgets/detail/article_detail_top_bar.dart';
import 'package:flutter_basic/features/articles/widgets/detail/article_sections_card.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class ArticleDetailScreen extends StatefulWidget {
  const ArticleDetailScreen({required this.article});

  final Article article;

  @override
  State<ArticleDetailScreen> createState() => _ArticleDetailScreenState();
}

class _ArticleDetailScreenState extends State<ArticleDetailScreen> {
  final scrollController = ScrollController();
  final commentsKey = GlobalKey();

  bool isSaved = false;
  bool isLiked = false;

  @override
  void dispose() {
    scrollController.dispose();
    super.dispose();
  }

  int get likeCount {
    final base = int.tryParse(widget.article.likes.replaceAll(',', '')) ?? 0;
    return isLiked ? base + 1 : base;
  }

  void toggleSaved() {
    setState(() => isSaved = !isSaved);
    _showMessage(isSaved ? 'Saved to your reading list' : 'Removed from saved');
  }

  void scrollToComments() {
    final context = commentsKey.currentContext;
    if (context == null) return;

    Scrollable.ensureVisible(
      context,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOut,
    );
  }

  void showMoreOptions() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(LucideIcons.link, size: 20),
              title: const Text('Copy link'),
              onTap: () => Navigator.pop(sheetContext),
            ),
            ListTile(
              leading: const Icon(LucideIcons.flag, size: 20),
              title: const Text('Report article'),
              onTap: () => Navigator.pop(sheetContext),
            ),
            ListTile(
              leading: const Icon(LucideIcons.eyeOff, size: 20),
              title: const Text('Show fewer like this'),
              onTap: () => Navigator.pop(sheetContext),
            ),
          ],
        ),
      ),
    );
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), duration: const Duration(seconds: 1)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final article = widget.article;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          controller: scrollController,
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ArticleDetailCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ArticleDetailTopBar(
                      isSaved: isSaved,
                      onBack: () => Navigator.pop(context),
                      onSavePressed: toggleSaved,
                      onSharePressed: () => _showMessage('Sharing article'),
                      onMorePressed: showMoreOptions,
                    ),
                    const SizedBox(height: 18),
                    ArticleDetailHero(
                      article: article,
                      isLiked: isLiked,
                      likeCount: likeCount,
                      commentCount: article.commentList.length,
                      onLikePressed: () => setState(() => isLiked = !isLiked),
                      onCommentsPressed: scrollToComments,
                    ),
                  ],
                ),
              ),
              if (article.sections.isNotEmpty) ...[
                const SizedBox(height: 14),
                ArticleSectionsCard(sections: article.sections),
              ],
              const SizedBox(height: 14),
              Container(
                key: commentsKey,
                child: ArticleCommentsCard(comments: article.commentList),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
