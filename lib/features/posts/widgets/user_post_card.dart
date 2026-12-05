import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import 'package:flutter_basic/features/posts/models/post.dart';
import 'package:flutter_basic/features/posts/widgets/hashtag_text.dart';
import 'package:flutter_basic/features/posts/widgets/post_actions_row.dart';
import 'package:flutter_basic/features/posts/widgets/post_header.dart';
import 'package:flutter_basic/features/posts/widgets/post_image_grid.dart';
import 'package:flutter_basic/features/posts/widgets/post_stickers.dart';

class UserPostCard extends StatelessWidget {
  const UserPostCard({
    required this.post,
    this.horizontalPadding = 16,
    this.isNested = false,
    this.showActions = true,
  });

  final Post post;
  final double horizontalPadding;
  final bool isNested;
  final bool showActions;

  @override
  Widget build(BuildContext context) {
    final sticker = extractPostSticker(post.content);
    final content = removePostStickerToken(post.content);
    final shouldShowText = content.isNotEmpty;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: isNested
            ? BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              )
            : BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFE2E8F0)),
                color: Colors.white,
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x080F172A),
                    blurRadius: 12,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // The post inside a share is only a preview, so the follow
            // button and the options menu stay on the share itself.
            PostHeader(
              post: post,
              showOptions: !isNested,
              showFollow: !isNested,
            ),
            if (shouldShowText) ...[
              const SizedBox(height: 12),
              _PostContent(text: content),
            ],
            if (sticker != null) ...[
              SizedBox(height: shouldShowText ? 8 : 12),
              Align(
                alignment: Alignment.centerLeft,
                child: PostStickerAnimation(sticker: sticker),
              ),
            ],
            if (post.images.isNotEmpty) ...[
              const SizedBox(height: 12),
              PostImageGrid(images: post.images),
            ],
            if (showActions) ...[
              const SizedBox(height: 12),
              PostActionsRow(post: post),
            ],
          ],
        ),
      ),
    );
  }
}

class _PostContent extends StatefulWidget {
  const _PostContent({required this.text});

  final String text;

  @override
  State<_PostContent> createState() => _PostContentState();
}

class _PostContentState extends State<_PostContent> {
  bool _isExpanded = false;
  static const String _moreText = '... more';

  @override
  Widget build(BuildContext context) {
    final content = widget.text;
    const textStyle = TextStyle(
      color: Color(0xFF111827),
      fontSize: 15,
      fontWeight: FontWeight.w500,
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final textSpan = TextSpan(text: content, style: textStyle);
        final textPainter = TextPainter(
          text: textSpan,
          maxLines: 2,
          textDirection: Directionality.of(context),
        );
        textPainter.layout(maxWidth: constraints.maxWidth);
        final shouldShowSeeMore = textPainter.didExceedMaxLines;
        final collapsedText = shouldShowSeeMore
            ? _buildCollapsedText(
                content: content,
                style: textStyle,
                maxWidth: constraints.maxWidth,
                textDirection: Directionality.of(context),
              )
            : content;

        if (_isExpanded || !shouldShowSeeMore) {
          return Text.rich(
            TextSpan(
              children: [
                ...buildHashtagTextSpans(
                  content,
                  normalStyle: textStyle,
                  linkify: true,
                ),
                if (shouldShowSeeMore)
                  TextSpan(
                    text: ' less',
                    style: const TextStyle(
                      color: Color(0xFF6B7280),
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                    recognizer: TapGestureRecognizer()
                      ..onTap = () {
                        setState(() => _isExpanded = false);
                      },
                  ),
              ],
            ),
          );
        }

        return Text.rich(
          TextSpan(
            children: [
              ...buildHashtagTextSpans(
                collapsedText,
                normalStyle: textStyle,
                linkify: true,
              ),
              TextSpan(
                text: _moreText,
                style: const TextStyle(
                  color: Color(0xFF6B7280),
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
                recognizer: TapGestureRecognizer()
                  ..onTap = () {
                    setState(() => _isExpanded = true);
                  },
              ),
            ],
          ),
        );
      },
    );
  }

  String _buildCollapsedText({
    required String content,
    required TextStyle style,
    required double maxWidth,
    required TextDirection textDirection,
  }) {
    var low = 0;
    var high = content.length;

    while (low < high) {
      final mid = (low + high + 1) ~/ 2;
      final candidate = content.substring(0, mid).trimRight();
      final painter = TextPainter(
        text: TextSpan(text: '$candidate$_moreText', style: style),
        maxLines: 2,
        textDirection: textDirection,
      );
      painter.layout(maxWidth: maxWidth);

      if (painter.didExceedMaxLines) {
        high = mid - 1;
      } else {
        low = mid;
      }
    }

    return content.substring(0, low).trimRight();
  }
}
