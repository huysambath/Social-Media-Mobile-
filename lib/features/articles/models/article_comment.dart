class ArticleComment {
  const ArticleComment({
    required this.name,
    required this.timeAgo,
    required this.message,
    required this.likes,
    this.avatarPath,
    this.profileImageUrl,
    this.replyTo,
  });

  final String name;
  final String timeAgo;
  final String message;
  final int likes;

  /// Bundled asset used by the seeded/mock comments.
  final String? avatarPath;

  /// Network profile photo, used for comments posted by the logged-in user.
  final String? profileImageUrl;

  /// Name this comment answers, rendered as a blue mention and indented.
  final String? replyTo;
}
