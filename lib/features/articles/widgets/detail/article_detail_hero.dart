import 'package:flutter/material.dart';
import 'package:flutter_basic/features/articles/models/article.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class ArticleDetailHero extends StatelessWidget {
  const ArticleDetailHero({
    required this.article,
    required this.isLiked,
    required this.likeCount,
    required this.commentCount,
    required this.onLikePressed,
    required this.onCommentsPressed,
  });

  final Article article;
  final bool isLiked;
  final int likeCount;
  final int commentCount;
  final VoidCallback onLikePressed;
  final VoidCallback onCommentsPressed;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
          decoration: BoxDecoration(
            color: const Color(0xFFEFF6FF),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            article.tag,
            style: const TextStyle(
              color: Color(0xFF1E293B),
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        const SizedBox(height: 14),
        Text(
          article.title,
          style: const TextStyle(
            color: Color(0xFF0F172A),
            fontSize: 22,
            height: 1.22,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          article.description,
          style: const TextStyle(
            color: Color(0xFF64748B),
            fontSize: 15.5,
            height: 1.45,
          ),
        ),
        const SizedBox(height: 18),
        Row(
          children: [
            CircleAvatar(
              radius: 19,
              backgroundImage: AssetImage(article.authorAvatarPath),
            ),
            const SizedBox(width: 10),
            Flexible(
              child: Text(
                article.authorName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Color(0xFF0F172A),
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            const SizedBox(width: 6),
            const Icon(
              Icons.verified_rounded,
              size: 18,
              color: Color(0xFF2563EB),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 18,
          runSpacing: 10,
          children: [
            _MetaItem(icon: LucideIcons.calendar, label: article.publishedDate),
            _MetaItem(icon: LucideIcons.clock, label: article.readTime),
            _MetaItem(icon: LucideIcons.eye, label: '${article.views} views'),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            _MetaItem(
              icon: LucideIcons.heart,
              label: '$likeCount',
              isActive: isLiked,
              onPressed: onLikePressed,
            ),
            const SizedBox(width: 18),
            _MetaItem(
              icon: LucideIcons.messageCircle,
              label: '$commentCount',
              onPressed: onCommentsPressed,
            ),
          ],
        ),
        const SizedBox(height: 14),
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Image.asset(
            article.imagePath,
            width: double.infinity,
            height: 210,
            fit: BoxFit.cover,
          ),
        ),
      ],
    );
  }
}

class _MetaItem extends StatelessWidget {
  const _MetaItem({
    required this.icon,
    required this.label,
    this.isActive = false,
    this.onPressed,
  });

  final IconData icon;
  final String label;
  final bool isActive;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final color = isActive ? const Color(0xFFE11D48) : const Color(0xFF64748B);

    final content = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 17, color: color),
        const SizedBox(width: 6),
        Text(label, style: TextStyle(color: color, fontSize: 14)),
      ],
    );

    if (onPressed == null) return content;

    return InkWell(
      onTap: onPressed,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 4),
        child: content,
      ),
    );
  }
}
