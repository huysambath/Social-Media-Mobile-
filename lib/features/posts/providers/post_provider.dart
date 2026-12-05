import 'package:flutter/foundation.dart';

import 'package:flutter_basic/features/posts/models/post.dart';
import 'package:flutter_basic/features/posts/models/post_create_request.dart';
import 'package:flutter_basic/features/posts/models/post_update_request.dart';
import 'package:flutter_basic/features/posts/models/post_share.dart';
import 'package:flutter_basic/features/posts/models/share_create_request.dart';
import 'package:flutter_basic/features/posts/services/post_service.dart';
import 'package:flutter_basic/features/posts/services/share_service.dart';

class PostProvider extends ChangeNotifier {
  PostProvider({PostService? postService, ShareService? shareService}) {
    this.postService = postService ?? PostService();
    this.shareService = shareService ?? ShareService();
  }

  late final PostService postService;
  late final ShareService shareService;

  List<Post> posts = [];
  final List<PostShare> shares = [];
  final Set<int> updatingPostIds = {};
  final Set<int> updatingShareIds = {};
  final Set<int> editingPostIds = {};
  final Set<int> deletingPostIds = {};
  final Set<int> sharingPostIds = {};
  final Set<int> deletingShareIds = {};
  final Set<int> editingShareIds = {};

  bool isLoading = false;
  bool isSharesLoading = false;
  String? errorMessage;
  String? shareErrorMessage;

  // Gets all posts from the API.
  Future<void> loadPosts() async {
    if (isLoading) return;

    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      posts = List<Post>.of(await postService.fetchPosts());
    } catch (error) {
      errorMessage = error.toString();
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  // Loads everything displayed in the Home feed.
  Future<void> loadFeed() async {
    await Future.wait([loadPosts(), loadShares()]);
  }

  Future<void> refreshFeed() async {
    await loadFeed();
  }

  Future<void> loadShares() async {
    if (isSharesLoading) return;

    isSharesLoading = true;
    shareErrorMessage = null;
    notifyListeners();

    try {
      final fetchedShares = await shareService.fetchShares();
      shares
        ..clear()
        ..addAll(fetchedShares);
    } catch (error) {
      shareErrorMessage = error.toString();
    } finally {
      isSharesLoading = false;
      notifyListeners();
    }
  }

  // Creates a post and reloads the post list.
  Future<bool> createPost(PostCreateRequest request) async {
    try {
      await postService.createPost(request);
      await loadPosts();
      return true;
    } catch (error) {
      errorMessage = error.toString();
      notifyListeners();
      return false;
    }
  }

  // Folds posts found outside the main feed (e.g. search results) into the
  // tracked list, so their like/comment actions work like any other post.
  void ensureTracked(List<Post> foundPosts) {
    var changed = false;

    for (final post in foundPosts) {
      if (posts.every((tracked) => tracked.id != post.id)) {
        posts.add(post);
        changed = true;
      }
    }

    if (changed) notifyListeners();
  }

  Post? getPostById(int postId) {
    final index = posts.indexWhere((post) => post.id == postId);
    if (index == -1) return null;
    return posts[index];
  }

  // For destinations reached from outside the feed (e.g. a notification),
  // where only a bare postId is known. Returns the already-loaded post when
  // there is one, otherwise fetches it and folds it into the tracked list.
  Future<Post?> fetchAndTrackPost(int postId) async {
    final tracked = getPostById(postId);
    if (tracked != null) return tracked;

    try {
      final post = await postService.fetchPost(postId);
      ensureTracked([post]);
      return post;
    } catch (error) {
      return null;
    }
  }

  bool isPostDeleting(int postId) {
    return deletingPostIds.contains(postId);
  }

  bool isPostEditing(int postId) {
    return editingPostIds.contains(postId);
  }

  // Updates a post's content/media and merges the result into the feed.
  Future<bool> updatePost(int postId, PostUpdateRequest request) async {
    if (editingPostIds.contains(postId)) return false;

    final index = posts.indexWhere((post) => post.id == postId);
    if (index == -1) return false;

    editingPostIds.add(postId);
    errorMessage = null;
    notifyListeners();

    try {
      await postService.updatePost(postId, request);

      final current = posts[index];
      final images = <PostImage>[
        for (final media in request.media)
          PostImage(
            id: media.order,
            postId: postId,
            mediaUrl: media.mediaUrl,
            mediaType: media.mediaType,
            order: media.order,
          ),
      ];

      posts[index] = current.copyWith(content: request.content, images: images);
      return true;
    } catch (error) {
      errorMessage = error.toString();
      return false;
    } finally {
      editingPostIds.remove(postId);
      notifyListeners();
    }
  }

  Future<bool> deletePost(int postId) async {
    if (deletingPostIds.contains(postId)) return false;
    if (posts.every((post) => post.id != postId)) return false;

    deletingPostIds.add(postId);
    notifyListeners();

    try {
      await postService.deletePost(postId);
      posts.removeWhere((post) => post.id == postId);
      return true;
    } catch (error) {
      errorMessage = error.toString();
      return false;
    } finally {
      deletingPostIds.remove(postId);
      notifyListeners();
    }
  }

  bool isLikeUpdating(int postId) {
    return updatingPostIds.contains(postId);
  }

  bool isShareLikeUpdating(int shareId) {
    return updatingShareIds.contains(shareId);
  }

  PostShare? getShareById(int shareId) {
    final index = shares.indexWhere((share) => share.id == shareId);
    if (index == -1) return null;

    return shares[index];
  }

  bool isPostSharing(int postId) {
    return sharingPostIds.contains(postId);
  }

  Future<bool> sharePost(int postId, String caption) async {
    if (sharingPostIds.contains(postId)) return false;

    sharingPostIds.add(postId);
    shareErrorMessage = null;
    notifyListeners();

    try {
      // Save the share on the backend.
      final createdShare = await shareService.createShare(
        postId,
        ShareCreateRequest(caption: caption),
      );

      // Show it immediately at the top of Home.
      shares.insert(0, createdShare);

      // Use the count returned by the backend.
      _updatePostShareCount(postId, createdShare.post.shareCount);

      return true;
    } catch (error) {
      shareErrorMessage = error.toString();
      return false;
    } finally {
      sharingPostIds.remove(postId);
      notifyListeners();
    }
  }

  bool isShareDeleting(int shareId) {
    return deletingShareIds.contains(shareId);
  }

  bool isShareEditing(int shareId) {
    return editingShareIds.contains(shareId);
  }

  // Updates a share's caption and merges the result into Home.
  Future<bool> updateShareCaption(int shareId, String caption) async {
    if (editingShareIds.contains(shareId)) return false;

    final index = shares.indexWhere((share) => share.id == shareId);
    if (index == -1) return false;

    editingShareIds.add(shareId);
    shareErrorMessage = null;
    notifyListeners();

    try {
      await shareService.updateShare(
        shareId,
        ShareCreateRequest(caption: caption),
      );

      shares[index] = shares[index].copyWith(caption: caption.trim());
      return true;
    } catch (error) {
      shareErrorMessage = error.toString();
      return false;
    } finally {
      editingShareIds.remove(shareId);
      notifyListeners();
    }
  }

  // Removes one of my shares from the backend and from Home.
  Future<bool> deleteShare(int shareId) async {
    // Ignore a second tap while the first one is still running.
    if (deletingShareIds.contains(shareId)) return false;

    // Find the share so we know which post loses a share count.
    final index = shares.indexWhere((share) => share.id == shareId);
    if (index == -1) return false;

    final postId = shares[index].postId;

    deletingShareIds.add(shareId);
    shareErrorMessage = null;
    notifyListeners();

    try {
      await shareService.deleteShare(shareId);

      // Take it off the screen.
      shares.removeAt(index);

      // The backend lowered the count too, so match it here.
      _lowerPostShareCount(postId);

      return true;
    } catch (error) {
      shareErrorMessage = error.toString();
      return false;
    } finally {
      deletingShareIds.remove(shareId);
      notifyListeners();
    }
  }

  void _lowerPostShareCount(int postId) {
    final index = posts.indexWhere((post) => post.id == postId);
    if (index == -1) return;

    final currentCount = posts[index].shareCount;
    if (currentCount <= 0) return;

    posts[index] = posts[index].copyWith(shareCount: currentCount - 1);
  }

  void _updatePostShareCount(int postId, int shareCount) {
    final index = posts.indexWhere((post) => post.id == postId);
    if (index == -1) return;

    posts[index] = posts[index].copyWith(shareCount: shareCount);
  }

  // Adds a love reaction or removes the current reaction.
  Future<bool> toggleLike(int postId) async {
    final index = posts.indexWhere((post) => post.id == postId);
    if (index == -1) return false;

    final post = posts[index];
    if (!post.isLiked) {
      return reactToPost(postId, 'love');
    }

    updatingPostIds.add(postId);
    notifyListeners();

    try {
      await postService.unlikePost(postId);

      var newLikeCount = post.likeCount;
      if (newLikeCount > 0) newLikeCount--;

      posts[index] = post.copyWith(
        isLiked: false,
        reactionType: '',
        likeCount: newLikeCount,
      );
      return true;
    } catch (error) {
      errorMessage = error.toString();
      return false;
    } finally {
      updatingPostIds.remove(postId);
      notifyListeners();
    }
  }

  // Adds a reaction or changes the existing reaction.
  Future<bool> reactToPost(int postId, String reactionType) async {
    final index = posts.indexWhere((post) => post.id == postId);
    if (index == -1) return false;
    if (updatingPostIds.contains(postId)) return false;

    final post = posts[index];
    final selectedReaction = reactionType.trim().toLowerCase();

    if (selectedReaction.isEmpty) return false;
    if (post.isLiked && post.reactionType == selectedReaction) return true;

    updatingPostIds.add(postId);
    notifyListeners();

    try {
      await postService.likePost(postId, reactionType: selectedReaction);

      var newLikeCount = post.likeCount;
      if (!post.isLiked) newLikeCount++;

      posts[index] = post.copyWith(
        isLiked: true,
        reactionType: selectedReaction,
        likeCount: newLikeCount,
      );
      return true;
    } catch (error) {
      errorMessage = error.toString();
      return false;
    } finally {
      updatingPostIds.remove(postId);
      notifyListeners();
    }
  }

  // A share carries its own reaction, so these mirror the post versions but
  // write to the share instead.
  Future<bool> toggleShareLike(int shareId) async {
    final index = shares.indexWhere((share) => share.id == shareId);
    if (index == -1) return false;

    final share = shares[index];
    if (!share.isLiked) {
      return reactToShare(shareId, 'love');
    }

    updatingShareIds.add(shareId);
    notifyListeners();

    try {
      await shareService.unlikeShare(shareId);

      var newLikeCount = share.likeCount;
      if (newLikeCount > 0) newLikeCount--;

      shares[index] = share.copyWith(
        isLiked: false,
        reactionType: '',
        likeCount: newLikeCount,
      );
      return true;
    } catch (error) {
      errorMessage = error.toString();
      return false;
    } finally {
      updatingShareIds.remove(shareId);
      notifyListeners();
    }
  }

  Future<bool> reactToShare(int shareId, String reactionType) async {
    final index = shares.indexWhere((share) => share.id == shareId);
    if (index == -1) return false;
    if (updatingShareIds.contains(shareId)) return false;

    final share = shares[index];
    final selectedReaction = reactionType.trim().toLowerCase();

    if (selectedReaction.isEmpty) return false;
    if (share.isLiked && share.reactionType == selectedReaction) return true;

    updatingShareIds.add(shareId);
    notifyListeners();

    try {
      await shareService.likeShare(shareId, reactionType: selectedReaction);

      var newLikeCount = share.likeCount;
      if (!share.isLiked) newLikeCount++;

      shares[index] = share.copyWith(
        isLiked: true,
        reactionType: selectedReaction,
        likeCount: newLikeCount,
      );
      return true;
    } catch (error) {
      errorMessage = error.toString();
      return false;
    } finally {
      updatingShareIds.remove(shareId);
      notifyListeners();
    }
  }

  void updateShareCommentCount(int shareId, int count) {
    final index = shares.indexWhere((share) => share.id == shareId);
    if (index == -1) return;

    shares[index] = shares[index].copyWith(commentCount: count);
    notifyListeners();
  }

  void updateCommentCount(int postId, int count) {
    final index = posts.indexWhere((post) => post.id == postId);
    if (index == -1) return;

    posts[index] = posts[index].copyWith(commentCount: count);
    notifyListeners();
  }

  void clearPosts() {
    posts.clear();
    shares.clear();
    updatingPostIds.clear();
    updatingShareIds.clear();
    editingPostIds.clear();
    deletingPostIds.clear();
    sharingPostIds.clear();
    deletingShareIds.clear();
    errorMessage = null;
    shareErrorMessage = null;
    isSharesLoading = false;
    notifyListeners();
  }
}
