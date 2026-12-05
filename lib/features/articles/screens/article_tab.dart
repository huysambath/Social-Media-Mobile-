import 'package:flutter/material.dart';
import 'package:flutter_basic/app/routes/app_routes.dart';
import 'package:flutter_basic/features/articles/models/article.dart';
import 'package:flutter_basic/features/articles/models/article_feed.dart';
import 'package:flutter_basic/features/articles/utils/article_feed_filter.dart';
import 'package:flutter_basic/features/articles/utils/article_sort.dart';
import 'package:flutter_basic/features/articles/data/mock_articles.dart';
import 'package:flutter_basic/features/articles/widgets/article_card.dart';
import 'package:flutter_basic/features/articles/widgets/article_category_selector.dart';
import 'package:flutter_basic/features/articles/widgets/article_empty_state.dart';
import 'package:flutter_basic/features/articles/widgets/article_search_header.dart';
import 'package:flutter_basic/features/articles/widgets/article_sort_tabs.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class ArticleTab extends StatefulWidget {
  const ArticleTab();

  @override
  State<ArticleTab> createState() => _ArticleTabState();
}

class _ArticleTabState extends State<ArticleTab> {
  final searchController = TextEditingController();

  int selectedCategoryIndex = 0;
  int selectedSortIndex = 0;
  String searchQuery = '';

  static const categories = [
    ArticleCategory('Following', LucideIcons.userRound, ArticleFeed.following),
    ArticleCategory(
      'General Posts',
      LucideIcons.fileText,
      ArticleFeed.generalPosts,
    ),
    ArticleCategory('Code Life', LucideIcons.codeXml, ArticleFeed.codeLife),
    ArticleCategory('Rankings', LucideIcons.trophy, ArticleFeed.rankings),
  ];

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  ArticleFeed get selectedFeed => categories[selectedCategoryIndex].feed;

  List<Article> get visibleArticles {
    final query = searchQuery.trim().toLowerCase();

    // Step 1: keep only the articles in the category card the user picked.
    final inFeed = filterByFeed(mockArticles, selectedFeed);

    // Step 2: keep only the articles that match the search box.
    final matches = query.isEmpty
        ? inFeed
        : inFeed.where((article) {
            return article.title.toLowerCase().contains(query) ||
                article.description.toLowerCase().contains(query) ||
                article.tag.toLowerCase().contains(query);
          }).toList();

    // Step 3: order them by the tab the user picked.
    if (feedKeepsOwnOrder(selectedFeed)) return matches;

    if (selectedSortIndex == 1) return sortByLatest(matches);

    return sortByPopular(matches);
  }

  @override
  Widget build(BuildContext context) {
    final filteredArticles = visibleArticles;

    return ColoredBox(
      color: Colors.white,
      child: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(18, 20, 18, 125),
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ArticleSearchHeader(
                controller: searchController,
                onSearchChanged: (value) => setState(() => searchQuery = value),
              ),
              const SizedBox(height: 14),
              ArticleCategorySelector(
                categories: categories,
                selectedIndex: selectedCategoryIndex,
                onSelected: (index) =>
                    setState(() => selectedCategoryIndex = index),
              ),
              const SizedBox(height: 16),
              if (feedKeepsOwnOrder(selectedFeed))
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 14),
                  child: Text(
                    'Top $rankingsLength most read',
                    style: TextStyle(
                      color: Color(0xFF111827),
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                )
              else
                ArticleSortTabs(
                  selectedIndex: selectedSortIndex,
                  onSelected: (index) =>
                      setState(() => selectedSortIndex = index),
                ),
              const SizedBox(height: 8),
              if (filteredArticles.isEmpty)
                const ArticleEmptyState()
              else
                for (final article in filteredArticles) ...[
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
          ),
        ),
      ),
    );
  }
}
