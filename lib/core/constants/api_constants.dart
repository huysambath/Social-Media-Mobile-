class ApiConstants {
  // This class only contains static values, so it should not be created.
  const ApiConstants._();

  // This is the main address of your Go backend.
  //
  // The simulator shares the Mac's network, so 127.0.0.1 reaches the API. A
  // real phone cannot use it, because there that address is the phone itself.
  // Run a real phone through scripts/run_device.sh instead: it looks up the
  // Mac's current Wi-Fi address and passes it in, so switching networks needs
  // no edit here.
  static const baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://127.0.0.1:8080/api/v1/mobile',
  );

  // Authentication paths
  static const loginPath = '/auth/login';
  static const registerPath = '/users/register';
  static const mePath = '/users/me';
  static const usersPath = '/users/';

  static String updateUserPath(int userId) {
    return '/users/update/$userId';
  }

  // Post paths
  static const postsPath = '/posts/';
  static const createPostPath = '/posts/create';

  static String deletePostPath(int postId) {
    return '/posts/delete/$postId';
  }

  static String updatePostPath(int postId) {
    return '/posts/update/$postId';
  }

  static String postByIdPath(int postId) {
    return '/posts/$postId';
  }

  // Story paths
  static const storiesPath = '/stories/';
  static const createStoryPath = '/stories/create';
  static String viewStoryPath(int storyId) {
    return '/stories/$storyId/view';
  }

  static String deleteStoryPath(int storyId) {
    return '/stories/delete/$storyId';
  }

  // Like path
  static const likesPath = '/likes/';

  // Delete-reaction path
  static String likeTargetPath(String targetType, int targetId) {
    return '/likes/$targetType/$targetId';
  }

  // Comment paths
  static String commentsForPostPath(int postId) {
    return '/comments/post/$postId';
  }

  static const createCommentPath = '/comments/create';

  static String deleteCommentPath(int commentId) {
    return '/comments/delete/$commentId';
  }

  // Share comment paths. A share holds its own comments, so they live on
  // their own endpoints instead of the post's.
  static String commentsForSharePath(int shareId) {
    return '/share-comments/share/$shareId';
  }

  static const createShareCommentPath = '/share-comments/create';

  static String deleteShareCommentPath(int commentId) {
    return '/share-comments/$commentId';
  }

  // Notification paths
  static const notificationsPath = '/notifications/';
  static const unreadNotificationCountPath = '/notifications/unread-count';
  static const readAllNotificationsPath = '/notifications/read-all';

  static String readNotificationPath(int notificationId) {
    return '/notifications/$notificationId/read';
  }

  static String deleteNotificationPath(int notificationId) {
    return '/notifications/$notificationId';
  }

  // Upload path
  static const uploadImagePath = '/uploads/images';
  static const uploadVideoPath = '/uploads/videos';

  // Hosts that only ever resolve to the machine running the app, so a real
  // phone can never load media from them.
  static const _loopbackHosts = {'127.0.0.1', 'localhost', '0.0.0.0'};

  // Convert image paths into complete URLs
  static String mediaUrl(String value) {
    final path = value.trim();
    if (path.isEmpty) return '';

    final baseUri = Uri.parse(baseUrl);
    final origin = '${baseUri.scheme}://${baseUri.authority}';

    final uri = Uri.tryParse(path);
    if (uri != null && uri.hasScheme) {
      // Uploads store the host that was used when the file was sent, which is
      // usually 127.0.0.1. Repoint those at whichever backend we talk to now.
      if (!_loopbackHosts.contains(uri.host)) return path;

      final query = uri.hasQuery ? '?${uri.query}' : '';
      return '$origin${uri.path}$query';
    }

    final normalizedPath = path.startsWith('/') ? path : '/$path';
    return '$origin$normalizedPath';
  }

  // Share Post
  static const sharesPath = '/shares/';

  static String sharePostPath(int postId) {
    return '/shares/post/$postId';
  }

  static String deleteSharePath(int shareId) {
    return '/shares/delete/$shareId';
  }

  static String updateSharePath(int shareId) {
    return '/shares/update/$shareId';
  }

  // Save Post
  static const savesPath = '/saves/';
  static const createSavePath = '/saves/create';

  static String deleteSavePath(int postId) {
    return '/saves/delete/$postId';
  }

  // Follow
  static const String followsPath = '/follows';

  static String followersPath(int userId) {
    return '$followsPath/followers/$userId';
  }

  static String followingPath(int userId) {
    return '$followsPath/following/$userId';
  }

  static const String createFollowPath = '$followsPath/create';

  static String deleteFollowPath(int followingId) {
    return '$followsPath/delete/$followingId';
  }
}
