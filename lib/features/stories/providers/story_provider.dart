import 'package:flutter/foundation.dart';

import 'package:flutter_basic/features/stories/models/story.dart';
import 'package:flutter_basic/features/stories/models/story_create_request.dart';
import 'package:flutter_basic/features/stories/services/story_service.dart';

class StoryProvider extends ChangeNotifier {
  StoryProvider({StoryService? storyService}) {
    _storyService = storyService ?? StoryService();
  }

  late final StoryService _storyService;
  final List<Story> _stories = [];
  final Set<int> _updatingReactionIds = {};
  final Set<int> _viewedStoryIds = {};
  final Set<int> _deletingStoryIds = {};

  bool _isLoading = false;
  bool _hasLoaded = false;
  String? _errorMessage;

  List<Story> get stories => List.unmodifiable(_stories);
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Story? storyById(int storyId) {
    final index = _indexOfStory(storyId);
    if (index == -1) return null;
    return _stories[index];
  }

  bool isReactionUpdating(int storyId) {
    return _updatingReactionIds.contains(storyId);
  }

  bool isStoryDeleting(int storyId) {
    return _deletingStoryIds.contains(storyId);
  }

  bool isStorySeenLocally(int storyId) {
    return _viewedStoryIds.contains(storyId);
  }

  /// Marks one of MY OWN stories as seen, purely on-device: opening your own
  /// story should never call the "viewed" API, since that would count you as
  /// one of your own viewers.
  void markOwnStorySeen(int storyId) {
    if (!_viewedStoryIds.add(storyId)) return;
    notifyListeners();
  }

  /// The newest story for each user, used by the horizontal story strip.
  List<Story> get usersWithStories {
    final newestStoryByUser = <int, Story>{};
    final usersWithUnviewedStories = <int>{};

    for (final story in _stories) {
      newestStoryByUser.putIfAbsent(story.userId, () => story);
      if (!story.isViewed) usersWithUnviewedStories.add(story.userId);
    }

    return List.unmodifiable(
      newestStoryByUser.values.map((story) {
        return story.copyWith(
          isViewed: !usersWithUnviewedStories.contains(story.userId),
        );
      }),
    );
  }

  Future<void> loadStories({bool force = false}) async {
    if (_isLoading || (_hasLoaded && !force)) return;

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final stories = await _storyService.fetchStories();
      _viewedStoryIds.addAll(
        stories.where((story) => story.isViewed).map((story) => story.id),
      );
      _stories.clear();
      _stories.addAll(
        stories.map((story) {
          if (_viewedStoryIds.contains(story.id) && !story.isViewed) {
            return story.copyWith(isViewed: true);
          }
          return story;
        }),
      );
      _hasLoaded = true;
    } catch (error) {
      _errorMessage = error.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> refreshStories() async {
    await loadStories(force: true);
  }

  Future<void> createStory(StoryCreateRequest request) async {
    await _storyService.createStory(request);
    await refreshStories();
  }

  Future<bool> toggleStoryReaction(int storyId) async {
    final story = storyById(storyId);
    if (story == null) return false;

    if (story.isLiked) {
      return _updateStoryReaction(storyId, reactionType: '');
    }

    return reactToStory(storyId, 'love');
  }

  Future<bool> reactToStory(int storyId, String reactionType) {
    return _updateStoryReaction(storyId, reactionType: reactionType);
  }

  Future<bool> _updateStoryReaction(
    int storyId, {
    required String reactionType,
  }) async {
    if (_updatingReactionIds.contains(storyId)) return true;

    final index = _indexOfStory(storyId);
    if (index == -1) return false;

    final oldStory = _stories[index];
    final normalizedReaction = reactionType.trim().toLowerCase();
    final isRemoving = normalizedReaction.isEmpty;

    if (!isRemoving && oldStory.reactionType == normalizedReaction) {
      return true;
    }

    var reactCount = oldStory.reactCount;
    if (!oldStory.isLiked && !isRemoving) {
      reactCount++;
    } else if (oldStory.isLiked && isRemoving && reactCount > 0) {
      reactCount--;
    }

    _stories[index] = oldStory.copyWith(
      reactCount: reactCount,
      isLiked: !isRemoving,
      reactionType: normalizedReaction,
    );
    _updatingReactionIds.add(storyId);
    notifyListeners();

    try {
      if (isRemoving) {
        await _storyService.removeStoryReaction(storyId);
      } else {
        await _storyService.reactToStory(
          storyId,
          reactionType: normalizedReaction,
        );
      }
      return true;
    } catch (_) {
      final currentIndex = _indexOfStory(storyId);
      if (currentIndex != -1) _stories[currentIndex] = oldStory;
      return false;
    } finally {
      _updatingReactionIds.remove(storyId);
      notifyListeners();
    }
  }

  Future<bool> markStoryViewed(int storyId) async {
    if (_viewedStoryIds.contains(storyId)) return true;

    final index = _indexOfStory(storyId);
    if (index == -1) return false;

    final oldStory = _stories[index];
    if (oldStory.isViewed) {
      _viewedStoryIds.add(storyId);
      return true;
    }

    _viewedStoryIds.add(storyId);
    _stories[index] = oldStory.copyWith(
      viewCount: oldStory.viewCount + 1,
      isViewed: true,
    );
    notifyListeners();

    try {
      await _storyService.viewStory(storyId);
      return true;
    } catch (_) {
      final currentIndex = _indexOfStory(storyId);
      if (currentIndex != -1) _stories[currentIndex] = oldStory;
      _viewedStoryIds.remove(storyId);
      notifyListeners();
      return false;
    }
  }

  // Removes one of my stories from the backend and from the story strip.
  Future<bool> deleteStory(int storyId) async {
    if (_deletingStoryIds.contains(storyId)) return false;
    if (_indexOfStory(storyId) == -1) return false;

    _deletingStoryIds.add(storyId);
    _errorMessage = null;
    notifyListeners();

    try {
      await _storyService.deleteStory(storyId);

      _stories.removeWhere((story) => story.id == storyId);
      _viewedStoryIds.remove(storyId);
      return true;
    } catch (error) {
      _errorMessage = error.toString();
      return false;
    } finally {
      _deletingStoryIds.remove(storyId);
      notifyListeners();
    }
  }

  int _indexOfStory(int storyId) {
    return _stories.indexWhere((story) => story.id == storyId);
  }

  void clearStories() {
    _stories.clear();
    _updatingReactionIds.clear();
    _viewedStoryIds.clear();
    _deletingStoryIds.clear();
    _hasLoaded = false;
    _errorMessage = null;
    notifyListeners();
  }
}
