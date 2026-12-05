import 'package:flutter_basic/core/constants/api_constants.dart';
import 'package:flutter_basic/core/network/api_client.dart';
import 'package:flutter_basic/core/utils/date_time_utils.dart';
import 'package:flutter_basic/core/utils/json_utils.dart';
import 'package:flutter_basic/core/models/like_create_request.dart';
import 'package:flutter_basic/features/stories/models/story.dart';
import 'package:flutter_basic/features/stories/models/story_create_request.dart';

class StoryService {
  StoryService({ApiClient? client}) {
    _client = client ?? ApiClient();
  }

  late final ApiClient _client;

  Future<List<Story>> fetchStories() async {
    final response = await _client.dio.get(
      ApiConstants.storiesPath,
      options: await _client.authOptions(),
    );

    final payload = readMap(response.data);
    final nestedData = readMap(payload['data']);
    var storyResponse = payload;
    if (nestedData.isNotEmpty) {
      storyResponse = nestedData;
    }

    final stories = readList(storyResponse['stories']);
    final storyList = <Story>[];

    for (final storyJson in stories) {
      if (storyJson is Map<String, dynamic>) {
        storyList.add(Story.fromJson(storyJson));
      }
    }

    storyList.sort(_newestFirst);
    return storyList;
  }

  Future<void> createStory(StoryCreateRequest request) async {
    await _client.dio.post(
      ApiConstants.createStoryPath,
      data: request.toJson(),
      options: await _client.authOptions(),
    );
  }

  Future<void> reactToStory(int storyId, {String reactionType = 'love'}) async {
    await _client.dio.post(
      ApiConstants.likesPath,
      data: LikeCreateRequest(
        targetId: storyId,
        targetType: 'story',
        reactionType: reactionType,
      ).toJson(),
      options: await _client.authOptions(),
    );
  }

  Future<void> removeStoryReaction(int storyId) async {
    await _client.dio.delete(
      ApiConstants.likeTargetPath('story', storyId),
      options: await _client.authOptions(),
    );
  }

  Future<void> deleteStory(int storyId) async {
    await _client.dio.delete(
      ApiConstants.deleteStoryPath(storyId),
      options: await _client.authOptions(),
    );
  }

  Future<void> viewStory(int storyId) async {
    await _client.dio.post(
      ApiConstants.viewStoryPath(storyId),
      options: await _client.authOptions(),
    );
  }

  int _newestFirst(Story a, Story b) {
    return compareNewestFirst(
      firstDate: a.createdAt,
      secondDate: b.createdAt,
      firstId: a.id,
      secondId: b.id,
    );
  }
}
