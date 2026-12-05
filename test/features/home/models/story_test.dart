import 'package:flutter_basic/features/stories/models/story.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('reads story data from the API response', () {
    final story = Story.fromJson({
      'id': '7',
      'user_id': 12,
      'user_name': 'dymond',
      'first_name': 'Kong',
      'last_name': 'Dymond',
      'profile_image': '/uploads/dymond-profile.jpg',
      'media_url': '/uploads/story.jpg',
      'media_type': 'image',
      'caption': 'A new story',
      'react_count': '3',
      'is_liked': 1,
      'reaction_type': 'wow',
      'comment_count': 2,
      'view_count': 15,
      'is_viewed': true,
      'created_at': '2026-07-19T12:00:00Z',
      'expires_at': '2026-07-20T12:00:00Z',
    });

    expect(story.id, 7);
    expect(story.userId, 12);
    expect(story.userName, 'dymond');
    expect(story.firstName, 'Kong');
    expect(story.lastName, 'Dymond');
    expect(story.profileImage, '/uploads/dymond-profile.jpg');
    expect(story.displayName, 'Kong Dymond');
    expect(story.initials, 'KD');
    expect(story.mediaUrl, '/uploads/story.jpg');
    expect(story.reactCount, 3);
    expect(story.isLiked, isTrue);
    expect(story.reactionType, 'wow');
    expect(story.commentCount, 2);
    expect(story.viewCount, 15);
    expect(story.isViewed, isTrue);
    expect(story.createdAt, DateTime(2026, 7, 19, 12));
    expect(story.expiresAt, DateTime(2026, 7, 20, 12));
  });

  test('falls back to username when the full name is missing', () {
    final story = Story.fromJson({
      'id': 8,
      'user_id': 13,
      'user_name': 'sambath',
    });

    expect(story.displayName, 'sambath');
    expect(story.initials, 'S');
  });

  test('recognizes a video URL when the backend returns image type', () {
    final story = Story.fromJson({
      'id': 9,
      'user_id': 14,
      'user_name': 'heng',
      'media_url': 'http://127.0.0.1:3000/uploads/videos/story.mov',
      'media_type': 'image',
    });

    expect(story.mediaType, 'video');
    expect(story.isVideo, isTrue);
  });
}
