import 'package:flutter/material.dart';
import 'package:flutter_basic/features/articles/models/article_comment.dart';
import 'package:flutter_basic/features/articles/widgets/detail/article_comment_composer.dart';
import 'package:flutter_basic/features/articles/widgets/detail/article_comment_tile.dart';
import 'package:flutter_basic/features/articles/widgets/detail/article_detail_card.dart';
import 'package:flutter_basic/features/auth/provider/auth_provider.dart';
import 'package:provider/provider.dart';

class ArticleCommentsCard extends StatefulWidget {
  const ArticleCommentsCard({required this.comments});

  final List<ArticleComment> comments;

  @override
  State<ArticleCommentsCard> createState() => _ArticleCommentsCardState();
}

class _ArticleCommentsCardState extends State<ArticleCommentsCard> {
  final commentController = TextEditingController();

  late List<ArticleComment> comments = [...widget.comments];

  var likedComments = <int>{};
  String? replyTarget;
  int characterCount = 0;

  @override
  void dispose() {
    commentController.dispose();
    super.dispose();
  }

  void submitComment() {
    final text = commentController.text.trim();
    if (text.isEmpty) return;

    // Replies sit right under the comment they answer, everything else on top.
    final parentIndex = replyTarget == null
        ? -1
        : comments.indexWhere((comment) => comment.name == replyTarget);
    final insertAt = parentIndex == -1 ? 0 : parentIndex + 1;

    final me = context.read<AuthProvider>();

    setState(() {
      comments.insert(
        insertAt,
        ArticleComment(
          name: me.displayName,
          profileImageUrl: me.profileImage,
          timeAgo: 'Just now',
          message: text,
          likes: 0,
          replyTo: replyTarget,
        ),
      );
      likedComments = {
        for (final index in likedComments) index < insertAt ? index : index + 1,
      };
      commentController.clear();
      characterCount = 0;
      replyTarget = null;
    });

    FocusScope.of(context).unfocus();
  }

  void toggleLike(int index) {
    setState(() {
      if (!likedComments.remove(index)) likedComments.add(index);
    });
  }

  void replyTo(ArticleComment comment) {
    setState(() => replyTarget = comment.name);
  }

  @override
  Widget build(BuildContext context) {
    return ArticleDetailCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text(
                'Comments',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: const Color(0xFFF1F5F9),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '${comments.length}',
                  style: const TextStyle(
                    color: Color(0xFF475569),
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ArticleCommentComposer(
            controller: commentController,
            characterCount: characterCount,
            replyTarget: replyTarget,
            onChanged: (value) => setState(() => characterCount = value.length),
            onCancelReply: () => setState(() => replyTarget = null),
            onSubmit: submitComment,
          ),
          const SizedBox(height: 16),
          for (var index = 0; index < comments.length; index++) ...[
            if (index > 0) const SizedBox(height: 12),
            ArticleCommentTile(
              comment: comments[index],
              isLiked: likedComments.contains(index),
              onLikePressed: () => toggleLike(index),
              onReplyPressed: () => replyTo(comments[index]),
            ),
          ],
        ],
      ),
    );
  }
}
