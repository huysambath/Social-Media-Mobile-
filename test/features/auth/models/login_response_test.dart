import 'package:flutter_basic/features/auth/models/login_response.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('reads nested authentication and user data', () {
    final response = LoginResponse.fromJson({
      'data': {
        'auth': {'token': 'secret-token'},
        'user': {
          'id': '9',
          'user_name': 'dymond',
          'first_name': 'Kong',
          'last_name': 'Dymond',
          'profile_image': '/uploads/dymond.jpg',
        },
      },
    });

    expect(response.token, 'secret-token');
    expect(response.user.userId, 9);
    expect(response.user.userName, 'dymond');
    expect(response.user.firstName, 'Kong');
    expect(response.user.lastName, 'Dymond');
    expect(response.user.profileImage, '/uploads/dymond.jpg');
  });
}
