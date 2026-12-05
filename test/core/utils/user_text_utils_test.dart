import 'package:flutter_basic/core/utils/user_text_utils.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('uses a full name before the username', () {
    expect(
      buildDisplayName(
        firstName: 'Kong',
        lastName: 'Dymond',
        userName: 'dymond',
      ),
      'Kong Dymond',
    );
  });

  test('falls back to username and default name', () {
    expect(buildDisplayName(userName: ' dymond '), 'dymond');
    expect(buildDisplayName(), 'User');
  });

  test('builds initials from the available name', () {
    expect(buildInitials(firstName: 'Kong', lastName: 'Dymond'), 'KD');
    expect(buildInitials(userName: 'dymond'), 'D');
    expect(buildInitials(), 'U');
  });
}
