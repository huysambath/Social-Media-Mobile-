import 'package:flutter/material.dart';
import 'package:flutter_basic/features/posts/models/post.dart';
import 'package:flutter_basic/features/posts/models/saved_post.dart';
import 'package:flutter_basic/features/posts/services/save_service.dart';

class SaveProvider extends ChangeNotifier {
  SaveProvider({SaveService? saveService}) {
    _saveService = saveService ?? SaveService();
  }

  late final SaveService _saveService;

  final List<SavedPost> savedPosts = [];
  final Set<int> _savedPostIds = {};
  final Set<int> _updatingPostIds = {};

  bool isLoading = false;
  String? errorMessage;

  bool isSaved(int postId) {
    return _savedPostIds.contains(postId);
  }

  bool isUpdating(int postId) {
    return _updatingPostIds.contains(postId);
  }

  Future<void> loadSavedPosts() async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      final result = await _saveService.getSavedPosts();

      savedPosts
        ..clear()
        ..addAll(result);

      _savedPostIds
        ..clear()
        ..addAll(result.map((item) => item.post.id));
    } catch (error) {
      errorMessage = error.toString();
    }

    isLoading = false;
    notifyListeners();
  }

  Future<bool> toggleSave(Post post) async {
    if (isSaved(post.id)) {
      return removeSave(post.id);
    }

    return createSave(post);
  }

  Future<bool> createSave(Post post) async {
    if (isUpdating(post.id)) return false;

    _updatingPostIds.add(post.id);
    errorMessage = null;
    notifyListeners();

    try {
      final savedId = await _saveService.savePost(post.id);

      savedPosts.insert(
        0,
        SavedPost(savedId: savedId, savedAt: DateTime.now(), post: post),
      );

      _savedPostIds.add(post.id);
      return true;
    } catch (error) {
      errorMessage = error.toString();
      return false;
    } finally {
      _updatingPostIds.remove(post.id);
      notifyListeners();
    }
  }

  Future<bool> removeSave(int postId) async {
    if (isUpdating(postId)) return false;

    _updatingPostIds.add(postId);
    errorMessage = null;
    notifyListeners();

    try {
      await _saveService.removeSavedPost(postId);

      savedPosts.removeWhere((item) => item.post.id == postId);
      _savedPostIds.remove(postId);

      return true;
    } catch (error) {
      errorMessage = error.toString();
      return false;
    } finally {
      _updatingPostIds.remove(postId);
      notifyListeners();
    }
  }

  void clearSavedPosts() {
    savedPosts.clear();
    _savedPostIds.clear();
    _updatingPostIds.clear();
    errorMessage = null;
    isLoading = false;
    notifyListeners();
  }
}
