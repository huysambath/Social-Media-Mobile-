import 'package:flutter_basic/features/stories/models/story.dart';
import 'package:flutter_basic/features/stories/models/story_create_request.dart';
import 'package:flutter_basic/features/stories/providers/story_provider.dart';
import 'package:flutter_basic/features/stories/services/story_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('loads all stories and exposes one entry per user', () async {
    final provider = StoryProvider(
      storyService: _FakeStoryService([
        _story(id: 3, userId: 10),
        _story(id: 2, userId: 10),
        _story(id: 1, userId: 11),
      ]),
    );
    addTearDown(provider.dispose);

    await provider.loadStories();

    expect(provider.stories.map((story) => story.id), [3, 2, 1]);
    expect(provider.usersWithStories.map((story) => story.id), [3, 1]);
    expect(provider.errorMessage, isNull);
  });

  test('keeps a user active until all of their stories are viewed', () async {
    final service = _FakeStoryService([
      _story(id: 2, userId: 10),
      _story(id: 1, userId: 10),
    ]);
    final provider = StoryProvider(storyService: service);
    addTearDown(provider.dispose);

    await provider.loadStories();
    await provider.markStoryViewed(2);

    expect(provider.usersWithStories.single.isViewed, isFalse);

    await provider.markStoryViewed(1);

    expect(provider.usersWithStories.single.isViewed, isTrue);
  });

  test('keeps an error available for retry when loading fails', () async {
    final provider = StoryProvider(
      storyService: _FakeStoryService(const [], shouldFail: true),
    );
    addTearDown(provider.dispose);

    await provider.loadStories();

    expect(provider.stories, isEmpty);
    expect(provider.errorMessage, isNotNull);
    expect(provider.isLoading, isFalse);
  });

  test('creates a story and refreshes the story list', () async {
    final service = _FakeStoryService(const []);
    final provider = StoryProvider(storyService: service);
    addTearDown(provider.dispose);
    const request = StoryCreateRequest(
      mediaUrl: '/uploads/new-story.jpg',
      mediaType: 'image',
      caption: 'Today',
    );

    await provider.createStory(request);

    expect(service.createdRequest, same(request));
    expect(provider.stories.single.mediaUrl, '/uploads/new-story.jpg');
  });

  test('adds, changes, and removes a story reaction', () async {
    final service = _FakeStoryService([_story(id: 1, userId: 10)]);
    final provider = StoryProvider(storyService: service);
    addTearDown(provider.dispose);
    await provider.loadStories();

    expect(await provider.toggleStoryReaction(1), isTrue);
    expect(provider.stories.single.reactCount, 1);
    expect(provider.stories.single.reactionType, 'love');
    expect(service.lastReaction, 'love');

    expect(await provider.reactToStory(1, 'haha'), isTrue);
    expect(provider.stories.single.reactCount, 1);
    expect(provider.stories.single.reactionType, 'haha');
    expect(service.lastReaction, 'haha');

    expect(await provider.toggleStoryReaction(1), isTrue);
    expect(provider.stories.single.reactCount, 0);
    expect(provider.stories.single.isLiked, isFalse);
    expect(service.removedStoryId, 1);
  });

  test('restores a story reaction when the API fails', () async {
    final service = _FakeStoryService([
      _story(id: 1, userId: 10),
    ], shouldReactionFail: true);
    final provider = StoryProvider(storyService: service);
    addTearDown(provider.dispose);
    await provider.loadStories();

    expect(await provider.toggleStoryReaction(1), isFalse);
    expect(provider.stories.single.reactCount, 0);
    expect(provider.stories.single.isLiked, isFalse);
    expect(provider.stories.single.reactionType, isEmpty);
  });

  test(
    'clears reactions and viewed state before another account loads',
    () async {
      final service = _FakeStoryService([_story(id: 1, userId: 10)]);
      final provider = StoryProvider(storyService: service);
      addTearDown(provider.dispose);
      await provider.loadStories();
      await provider.reactToStory(1, 'wow');
      await provider.markStoryViewed(1);

      expect(provider.stories.single.reactionType, 'wow');
      expect(provider.stories.single.isViewed, isTrue);

      provider.clearStories();
      service.stories = [_story(id: 1, userId: 10)];
      await provider.loadStories();

      expect(provider.stories.single.reactionType, isEmpty);
      expect(provider.stories.single.isLiked, isFalse);
      expect(provider.stories.single.isViewed, isFalse);
    },
  );

  test('records a story view only once and updates the count', () async {
    final service = _FakeStoryService([
      _story(id: 1, userId: 10, viewCount: 4),
    ]);
    final provider = StoryProvider(storyService: service);
    addTearDown(provider.dispose);
    await provider.loadStories();

    expect(await provider.markStoryViewed(1), isTrue);
    expect(await provider.markStoryViewed(1), isTrue);

    expect(provider.stories.single.viewCount, 5);
    expect(provider.stories.single.isViewed, isTrue);
    expect(service.viewedStoryIds, [1]);
  });

  test('restores the story view count when the API fails', () async {
    final service = _FakeStoryService([
      _story(id: 1, userId: 10, viewCount: 4),
    ], shouldViewFail: true);
    final provider = StoryProvider(storyService: service);
    addTearDown(provider.dispose);
    await provider.loadStories();

    expect(await provider.markStoryViewed(1), isFalse);
    expect(provider.stories.single.viewCount, 4);
    expect(provider.stories.single.isViewed, isFalse);
  });
}

Story _story({required int id, required int userId, int viewCount = 0}) {
  return Story(
    id: id,
    userId: userId,
    userName: 'User $userId',
    mediaUrl: '/uploads/$id.jpg',
    mediaType: 'image',
    reactCount: 0,
    commentCount: 0,
    viewCount: viewCount,
  );
}

class _FakeStoryService extends StoryService {
  _FakeStoryService(
    this.stories, {
    this.shouldFail = false,
    this.shouldReactionFail = false,
    this.shouldViewFail = false,
  });

  List<Story> stories;
  final bool shouldFail;
  final bool shouldReactionFail;
  final bool shouldViewFail;
  StoryCreateRequest? createdRequest;
  String? lastReaction;
  int? removedStoryId;
  final List<int> viewedStoryIds = [];

  @override
  Future<void> createStory(StoryCreateRequest request) async {
    createdRequest = request;
    stories = [
      Story(
        id: 20,
        userId: 10,
        userName: 'Current User',
        mediaUrl: request.mediaUrl,
        mediaType: 'image',
        caption: request.caption,
        reactCount: 0,
        commentCount: 0,
        viewCount: 0,
      ),
    ];
  }

  @override
  Future<void> reactToStory(int storyId, {String reactionType = 'love'}) async {
    if (shouldReactionFail) throw Exception('Could not react');
    lastReaction = reactionType;
  }

  @override
  Future<void> removeStoryReaction(int storyId) async {
    if (shouldReactionFail) throw Exception('Could not remove reaction');
    removedStoryId = storyId;
  }

  @override
  Future<void> viewStory(int storyId) async {
    if (shouldViewFail) throw Exception('Could not record view');
    viewedStoryIds.add(storyId);
  }

  @override
  Future<List<Story>> fetchStories() async {
    if (shouldFail) throw Exception('Could not load stories');
    return stories;
  }
}
