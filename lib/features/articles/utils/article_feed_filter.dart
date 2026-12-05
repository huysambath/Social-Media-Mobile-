import 'package:flutter_basic/features/articles/data/mock_articles.dart';
import 'package:flutter_basic/features/articles/models/article.dart';
import 'package:flutter_basic/features/articles/models/article_feed.dart';
import 'package:flutter_basic/features/articles/utils/article_sort.dart';

/// How many articles the "Rankings" category shows.
const rankingsLength = 5;

/// Keeps only the articles that belong to the category the reader picked.
List<Article> filterByFeed(List<Article> articles, ArticleFeed feed) {
  switch (feed) {
    // Written by someone the reader follows.
    case ArticleFeed.following:
      return articles.where((article) {
        return mockFollowedAuthors.contains(article.authorName);
      }).toList();

    // Everything that was published.
    case ArticleFeed.generalPosts:
      return articles;

    // Articles about the job itself instead of one language.
    case ArticleFeed.codeLife:
      return articles.where((article) {
        return mockCodeLifeTags.contains(article.tag.toLowerCase());
      }).toList();

    // The most read articles, always in view order.
    case ArticleFeed.rankings:
      return sortByPopular(articles).take(rankingsLength).toList();
  }
}

/// Rankings has its own order, so the Popular/Latest tabs do not apply.
bool feedKeepsOwnOrder(ArticleFeed feed) => feed == ArticleFeed.rankings;
