import 'package:flutter_basic/features/articles/models/article_comment.dart';
import 'package:flutter_basic/features/articles/models/article_section.dart';

class Article {
  const Article({
    required this.title,
    required this.description,
    required this.imagePath,
    required this.tag,
    required this.views,
    required this.likes,
    required this.comments,
    this.authorName = 'Huysambath',
    this.authorAvatarPath = 'assets/images/bath.png',
    this.publishedDate = 'May 20, 2024',
    this.publishedIso = '',
    this.readTime = '8 min read',
    this.sections = const [],
    this.commentList = const [],
  });

  final String title;
  final String description;
  final String imagePath;
  final String tag;
  final String views;
  final String likes;
  final String comments;
  final String authorName;
  final String authorAvatarPath;
  final String publishedDate;

  /// Same date as [publishedDate] but as "2024-05-20", so sorting is a
  /// plain string comparison.
  final String publishedIso;
  final String readTime;
  final List<ArticleSection> sections;
  final List<ArticleComment> commentList;
}
