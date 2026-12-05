import 'package:flutter_basic/core/storage/secure_storage.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('saves and restores the profile bio', () async {
    FlutterSecureStorage.setMockInitialValues({});
    final storage = SecureStorage();

    await storage.saveUserProfile(
      userId: 1,
      userName: 'yuri',
      firstName: 'Yu',
      lastName: 'Ri',
      bio: 'Building useful things.',
      coverUrl: '/uploads/cover.jpg',
    );

    final profile = await storage.getUserProfile();
    expect(profile.bio, 'Building useful things.');
    expect(profile.coverUrl, '/uploads/cover.jpg');
  });
}
