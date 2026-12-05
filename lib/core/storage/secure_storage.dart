import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SecureStorage {
  static const _tokenKey = 'token';
  static const _userIdKey = 'user_id';
  static const _userNameKey = 'user_name';
  static const _firstNameKey = 'first_name';
  static const _lastNameKey = 'last_name';
  static const _bioKey = 'bio';
  static const _profileImageKey = 'profile_image';
  static const _coverUrlKey = 'cover_url';

  SecureStorage({FlutterSecureStorage? storage}) {
    _storage = storage ?? const FlutterSecureStorage();
  }

  late final FlutterSecureStorage _storage;

  Future<void> saveToken(String token) async {
    await _storage.write(key: _tokenKey, value: token);
  }

  Future<String?> getToken() async {
    return _storage.read(key: _tokenKey);
  }

  // Saves the current user so the profile is available after app restart.
  Future<void> saveUserProfile({
    required int? userId,
    required String? userName,
    required String? firstName,
    required String? lastName,
    String? bio,
    String? profileImage,
    String? coverUrl,
  }) async {
    await _storage.write(key: _userIdKey, value: userId?.toString() ?? '');
    await _storage.write(key: _userNameKey, value: userName ?? '');
    await _storage.write(key: _firstNameKey, value: firstName ?? '');
    await _storage.write(key: _lastNameKey, value: lastName ?? '');
    await _storage.write(key: _bioKey, value: bio ?? '');
    await _storage.write(key: _profileImageKey, value: profileImage ?? '');
    await _storage.write(key: _coverUrlKey, value: coverUrl ?? '');
  }

  // Reads the user saved on this device.
  Future<StoredUserProfile> getUserProfile() async {
    final userId = await _storage.read(key: _userIdKey);
    final userName = await _storage.read(key: _userNameKey);
    final firstName = await _storage.read(key: _firstNameKey);
    final lastName = await _storage.read(key: _lastNameKey);
    final bio = await _storage.read(key: _bioKey);
    final profileImage = await _storage.read(key: _profileImageKey);
    final coverUrl = await _storage.read(key: _coverUrlKey);

    return StoredUserProfile(
      userId: int.tryParse(userId ?? ''),
      userName: _valueOrNull(userName),
      firstName: _valueOrNull(firstName),
      lastName: _valueOrNull(lastName),
      bio: _valueOrNull(bio),
      profileImage: _valueOrNull(profileImage),
      coverUrl: _valueOrNull(coverUrl),
    );
  }

  Future<void> logout() async {
    await _storage.deleteAll();
  }

  String? _valueOrNull(String? value) {
    if (value == null || value.isEmpty) return null;
    return value;
  }
}

class StoredUserProfile {
  const StoredUserProfile({
    this.userId,
    this.userName,
    this.firstName,
    this.lastName,
    this.bio,
    this.profileImage,
    this.coverUrl,
  });

  final int? userId;
  final String? userName;
  final String? firstName;
  final String? lastName;
  final String? bio;
  final String? profileImage;
  final String? coverUrl;
}
