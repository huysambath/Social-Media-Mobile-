import 'package:flutter/material.dart';

import 'package:flutter_basic/features/articles/models/article_feed.dart';

class ArticleCategory {
  const ArticleCategory(this.label, this.icon, this.feed);

  final String label;
  final IconData icon;
  final ArticleFeed feed;
}

class ArticleCategorySelector extends StatelessWidget {
  const ArticleCategorySelector({
    required this.categories,
    required this.selectedIndex,
    required this.onSelected,
  });

  final List<ArticleCategory> categories;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 96,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: categories.length,
        separatorBuilder: (_, _) => const SizedBox(width: 10),
        itemBuilder: (context, index) {
          return _ArticleCategoryCard(
            category: categories[index],
            isSelected: selectedIndex == index,
            onPressed: () => onSelected(index),
          );
        },
      ),
    );
  }
}

class _ArticleCategoryCard extends StatelessWidget {
  const _ArticleCategoryCard({
    required this.category,
    required this.isSelected,
    required this.onPressed,
  });

  final ArticleCategory category;
  final bool isSelected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final color = isSelected
        ? const Color(0xFF2563EB)
        : const Color(0xFF475569);

    return SizedBox(
      width: 102,
      child: Material(
        color: isSelected ? const Color(0xFFEEF4FF) : Colors.white,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isSelected
                    ? const Color(0xFFE4EDFF)
                    : const Color(0xFFF1F5F9),
              ),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 13),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(category.icon, color: color, size: 24),
                const SizedBox(height: 10),
                Text(
                  category.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: color,
                    fontSize: 13,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
