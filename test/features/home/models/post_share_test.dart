import 'package:flutter_basic/features/posts/models/post_share.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('reads a created share with its original post', () {
    final share = PostShare.fromJson({
      'id': 5,
      'post_id': 79,
      'user_id': 92,
      'user_name': 'yuri',
      'profile_image': '/uploads/images/yuri.jpg',
      'caption': 'loy mes',
      'created_at': '2026-07-30T15:27:16.507773Z',
      'post': {
        'id': 79,
        'user_id': 9,
        'first_name': 'Visal',
        'last_name': 'Bang',
        'user_name': 'bath',
        'profile_image': '/uploads/images/profile.jpg',
        'content': '',
        'like_count': 2,
        'comment_count': 1,
        'share_count': 1,
        'is_liked': false,
        'created_at': '2026-07-26T16:15:18.87751Z',
        'media': [
          {
            'id': 89,
            'post_id': 79,
            'media_url': '/uploads/images/shared.gif',
            'media_type': 'image',
            'order': 0,
          },
        ],
      },
    });

    expect(share.id, 5);
    expect(share.userId, 92);
    expect(share.profileImage, '/uploads/images/yuri.jpg');
    expect(share.caption, 'loy mes');
    expect(share.post.displayName, 'Visal Bang');
    expect(share.post.shareCount, 1);
    expect(share.post.images.single.id, 89);
  });
}
