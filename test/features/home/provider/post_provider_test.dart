import 'package:flutter_basic/features/posts/models/post.dart';
import 'package:flutter_basic/features/posts/models/post_share.dart';
import 'package:flutter_basic/features/posts/providers/post_provider.dart';
import 'package:flutter_basic/features/posts/services/post_service.dart';
import 'package:flutter_basic/features/posts/models/share_create_request.dart';
import 'package:flutter_basic/features/posts/services/share_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('loads posts and updates engagement counts', () async {
    final service = _FakePostService(posts: [_post()]);
    final provider = PostProvider(postService: service);
    addTearDown(provider.dispose);

    await provider.loadPosts();
    expect(provider.posts.single.id, 1);

    expect(await provider.toggleLike(1), isTrue);
    expect(provider.posts.single.isLiked, isTrue);
    expect(provider.posts.single.reactionType, 'love');
    expect(provider.posts.single.likeCount, 3);

    expect(await provider.reactToPost(1, 'haha'), isTrue);
    expect(provider.posts.single.reactionType, 'haha');
    expect(provider.posts.single.likeCount, 3);
    expect(service.lastReaction, 'haha');

    expect(await provider.toggleLike(1), isTrue);
    expect(provider.posts.single.isLiked, isFalse);
    expect(provider.posts.single.reactionType, isEmpty);
    expect(provider.posts.single.likeCount, 2);

    provider.updateCommentCount(1, 7);
    expect(provider.posts.single.commentCount, 7);
  });

  test('restores the previous like state when the API fails', () async {
    final service = _FakePostService(posts: [_post()], failLike: true);
    final provider = PostProvider(postService: service);
    addTearDown(provider.dispose);

    await provider.loadPosts();

    expect(await provider.toggleLike(1), isFalse);
    expect(provider.posts.single.isLiked, isFalse);
    expect(provider.posts.single.likeCount, 2);
  });

  test('deletes a post and removes it from the feed', () async {
    final service = _FakePostService(posts: [_post()]);
    final provider = PostProvider(postService: service);
    addTearDown(provider.dispose);

    await provider.loadPosts();

    expect(await provider.deletePost(1), isTrue);
    expect(service.deletedPostId, 1);
    expect(provider.posts, isEmpty);
  });

  test('shares a post and increases its share count', () async {
    final postService = _FakePostService(posts: [_post()]);
    final shareService = _FakeShareService();
    final provider = PostProvider(
      postService: postService,
      shareService: shareService,
    );
    addTearDown(provider.dispose);

    await provider.loadPosts();

    expect(await provider.sharePost(1, '  Worth sharing  '), isTrue);
    expect(shareService.sharedPostId, 1);
    expect(shareService.caption, 'Worth sharing');
    expect(provider.posts.single.shareCount, 1);
    expect(provider.shares.single.caption, 'Worth sharing');
    expect(provider.isPostSharing(1), isFalse);
  });

  test('keeps the share count when sharing fails', () async {
    final postService = _FakePostService(posts: [_post()]);
    final provider = PostProvider(
      postService: postService,
      shareService: _FakeShareService(shouldFail: true),
    );
    addTearDown(provider.dispose);

    await provider.loadPosts();

    expect(await provider.sharePost(1, ''), isFalse);
    expect(provider.posts.single.shareCount, 0);
    expect(provider.shareErrorMessage, isNotNull);
  });

  test('reloads persisted shares from the API', () async {
    final shareService = _FakeShareService(fetchedShares: [_postShare()]);
    final provider = PostProvider(
      postService: _FakePostService(posts: const []),
      shareService: shareService,
    );
    addTearDown(provider.dispose);

    await provider.loadShares();

    expect(shareService.fetchCount, 1);
    expect(provider.shares.single.id, 5);
    expect(provider.shares.single.caption, 'Worth sharing');
    expect(provider.shareErrorMessage, isNull);
  });
}

Post _post() {
  return const Post(
    id: 1,
    userId: 2,
    firstName: 'Kong',
    lastName: 'Dymond',
    userName: 'dymond',
    profileImage: '',
    content: 'Hello',
    likeCount: 2,
    commentCount: 1,
    isLiked: false,
    images: [],
  );
}

PostShare _postShare() {
  return PostShare(
    id: 5,
    postId: 1,
    userId: 92,
    userName: 'yuri',
    caption: 'Worth sharing',
    createdAt: DateTime.utc(2026, 7, 30),
    post: _post().copyWith(shareCount: 1),
  );
}

class _FakePostService extends PostService {
  _FakePostService({required this.posts, this.failLike = false});

  final List<Post> posts;
  final bool failLike;
  String? lastReaction;
  int? deletedPostId;

  @override
  Future<List<Post>> fetchPosts({
    int page = 1,
    int perPage = 20,
    String? search,
  }) async {
    return posts;
  }

  @override
  Future<void> likePost(int postId, {String reactionType = 'love'}) async {
    if (failLike) throw Exception('Like failed');
    lastReaction = reactionType;
  }

  @override
  Future<void> unlikePost(int postId) async {
    if (failLike) throw Exception('Unlike failed');
  }

  @override
  Future<void> deletePost(int postId) async {
    deletedPostId = postId;
  }
}

class _FakeShareService extends ShareService {
  _FakeShareService({this.shouldFail = false, this.fetchedShares = const []});

  final bool shouldFail;
  final List<PostShare> fetchedShares;
  int? sharedPostId;
  String? caption;
  int fetchCount = 0;

  @override
  Future<List<PostShare>> fetchShares({int page = 1, int perPage = 30}) async {
    fetchCount++;
    return fetchedShares;
  }

  @override
  Future<PostShare> createShare(int postId, ShareCreateRequest request) async {
    if (shouldFail) throw Exception('Share failed');
    sharedPostId = postId;
    caption = request.toJson()['caption'] as String;

    return PostShare(
      id: 5,
      postId: postId,
      userId: 92,
      userName: '',
      caption: caption!,
      createdAt: DateTime.utc(2026, 7, 30),
      post: _post().copyWith(shareCount: 1),
    );
  }
}
