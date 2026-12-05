import 'package:flutter_basic/features/articles/models/article.dart';

/// Turns a short count like "12.4k" or "1.1k" into a number we can sort by.
double parseCompactCount(String value) {
  final text = value.trim().toLowerCase().replaceAll(',', '');
  if (text.isEmpty) return 0;

  if (text.endsWith('k')) {
    final number = double.tryParse(text.substring(0, text.length - 1)) ?? 0;
    return number * 1000;
  }

  if (text.endsWith('m')) {
    final number = double.tryParse(text.substring(0, text.length - 1)) ?? 0;
    return number * 1000000;
  }

  return double.tryParse(text) ?? 0;
}

/// Newest first, using the sortable "2024-05-20" date on each article.
List<Article> sortByLatest(List<Article> articles) {
  final sorted = [...articles];
  sorted.sort((first, second) {
    return second.publishedIso.compareTo(first.publishedIso);
  });

  return sorted;
}

/// Most read first. Likes break the tie when two articles have equal views.
List<Article> sortByPopular(List<Article> articles) {
  final sorted = [...articles];
  sorted.sort((first, second) {
    final viewsCompare = parseCompactCount(
      second.views,
    ).compareTo(parseCompactCount(first.views));
    if (viewsCompare != 0) return viewsCompare;

    return parseCompactCount(
      second.likes,
    ).compareTo(parseCompactCount(first.likes));
  });

  return sorted;
}
