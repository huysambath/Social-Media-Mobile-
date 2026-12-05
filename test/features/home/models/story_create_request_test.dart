import 'package:flutter_basic/features/stories/models/story_create_request.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('serializes the story media and optional caption', () {
    const request = StoryCreateRequest(
      mediaUrl: '/uploads/story.jpg',
      mediaType: 'image',
      caption: 'A new story',
    );

    expect(request.toJson(), {
      'media_url': '/uploads/story.jpg',
      'media_type': 'image',
      'caption': 'A new story',
    });
  });

  test('serializes an omitted caption as null', () {
    const request = StoryCreateRequest(
      mediaUrl: '/uploads/story.mp4',
      mediaType: 'video',
    );

    expect(request.toJson(), {
      'media_url': '/uploads/story.mp4',
      'media_type': 'video',
      'caption': null,
    });
  });
}
