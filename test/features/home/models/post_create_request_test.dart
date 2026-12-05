import 'package:flutter_basic/features/posts/models/post_create_request.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('serializes post media using the create/update API shape', () {
    const request = PostCreateRequest(
      content: 'My video post',
      media: [
        PostMediaRequest(
          mediaUrl: 'https://example.com/video.mp4',
          mediaType: 'video',
        ),
        PostMediaRequest(
          mediaUrl: 'https://example.com/photo.jpg',
          mediaType: 'image',
        ),
      ],
    );

    expect(request.toJson(), {
      'content': 'My video post',
      'media': [
        {'media_url': 'https://example.com/video.mp4', 'media_type': 'video'},
        {'media_url': 'https://example.com/photo.jpg', 'media_type': 'image'},
      ],
    });
  });
}
