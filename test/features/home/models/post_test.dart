import 'package:flutter_basic/features/posts/models/post.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('reads post data and images safely', () {
    final post = Post.fromJson({
      'id': '12',
      'user_id': 9,
      'first_name': 'Kong',
      'last_name': 'Dymond',
      'content': 'Hello',
      'like_count': '3',
      'comment_count': 2,
      'share_count': 1,
      'is_liked': 1,
      'reaction_type': 'love',
      'media': [
        {
          'id': 4,
          'post_id': 12,
          'media_url': '/uploads/post.mp4',
          'media_type': 'video',
          'order': 1,
        },
      ],
    });

    expect(post.id, 12);
    expect(post.displayName, 'Kong Dymond');
    expect(post.initials, 'KD');
    expect(post.likeCount, 3);
    expect(post.shareCount, 1);
    expect(post.isLiked, isTrue);
    expect(post.reactionType, 'love');
    expect(post.images.single.mediaUrl, '/uploads/post.mp4');
    expect(post.images.single.mediaType, 'video');
    expect(post.images.single.isVideo, isTrue);
  });

  test('continues to read legacy image data', () {
    final post = Post.fromJson({
      'id': 12,
      'images': [
        {'image_url': '/uploads/post.jpg'},
      ],
    });

    expect(post.images.single.mediaUrl, '/uploads/post.jpg');
    expect(post.images.single.mediaType, 'image');
  });
}
