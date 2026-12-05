import 'package:flutter/material.dart';
import 'package:flutter_basic/features/articles/models/article_section.dart';
import 'package:flutter_basic/features/articles/widgets/detail/article_code_block.dart';
import 'package:flutter_basic/features/articles/widgets/detail/article_detail_card.dart';

class ArticleSectionsCard extends StatelessWidget {
  const ArticleSectionsCard({required this.sections});

  final List<ArticleSection> sections;

  @override
  Widget build(BuildContext context) {
    return ArticleDetailCard(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (var index = 0; index < sections.length; index++) ...[
            if (index > 0) const SizedBox(height: 26),
            _Section(index: index, section: sections[index]),
          ],
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.index, required this.section});

  final int index;
  final ArticleSection section;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '${index + 1}. ${section.title}',
          style: const TextStyle(
            color: Color(0xFF0F172A),
            fontSize: 19,
            height: 1.3,
            fontWeight: FontWeight.w800,
          ),
        ),
        if (section.body != null) ...[
          const SizedBox(height: 10),
          Text(
            section.body!,
            style: const TextStyle(
              color: Color(0xFF334155),
              fontSize: 15,
              height: 1.6,
            ),
          ),
        ],
        if (section.code != null) ...[
          const SizedBox(height: 16),
          ArticleCodeBlock(code: section.code!),
        ],
      ],
    );
  }
}
