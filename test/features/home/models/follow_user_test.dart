import 'package:flutter_basic/features/friends/models/follow_user.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('reads users and total from the follow response', () {
    final result = FollowList.fromResponse({
      'success': true,
      'data': {
        'users': [
          {
            'follow_id': 4,
            'id': 9,
            'first_name': 'Visal',
            'last_name': 'Bang',
            'user_name': 'bath',
            'profile_image': '/uploads/profile.jpg',
            'followed_at': '2026-07-31T10:00:00Z',
            'is_following': true,
          },
        ],
        'total': 1,
      },
    });

    expect(result.total, 1);
    expect(result.users.single.id, 9);
    expect(result.users.single.profileImage, '/uploads/profile.jpg');
    expect(result.users.single.isFollowing, isTrue);
  });
}
