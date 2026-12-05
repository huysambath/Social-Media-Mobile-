import 'package:flutter_basic/features/auth/models/user_profile.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('reads bio from the user API response', () {
    final profile = UserProfile.fromJson({
      'data': {
        'user': {
          'id': 1,
          'user_name': 'yuri',
          'bio': 'Building useful things.',
          'cover_url': '/uploads/cover.jpg',
        },
      },
    });

    expect(profile.bio, 'Building useful things.');
    expect(profile.coverUrl, '/uploads/cover.jpg');
  });
}
