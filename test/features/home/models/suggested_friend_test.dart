import 'package:flutter_basic/features/friends/models/suggested_friend.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('reads suggested friends from the users response', () {
    final result = SuggestedFriendList.fromResponse({
      'data': {
        'users': [
          {
            'id': 14,
            'first_name': 'Chit',
            'last_name': 'Takeo',
            'user_name': 'chit123',
            'bio': 'Learning every day',
            'profile_image': '/uploads/images/chit.jpg',
          },
        ],
      },
      'total': 1,
    });

    expect(result.total, 1);
    expect(result.users.single.id, 14);
    expect(result.users.single.displayName, 'Chit Takeo');
    expect(result.users.single.initials, 'CT');
  });
}
