import 'package:dio/dio.dart';
import 'package:flutter/material.dart';

import 'package:flutter_basic/core/storage/secure_storage.dart';
import 'package:flutter_basic/core/utils/user_text_utils.dart';
import 'package:flutter_basic/features/auth/models/login_request.dart';
import 'package:flutter_basic/features/auth/models/register_request.dart';
import 'package:flutter_basic/features/auth/services/auth_service.dart';

class AuthProvider extends ChangeNotifier {
  // Classes used to call the API and save local data.
  final AuthService authService = AuthService();
  final SecureStorage secureStorage = SecureStorage();

  // Values used by the login and register screens.
  bool isLoading = false;
  String? errorMessage;

  // Information about the logged-in user.
  int? userId;
  String? userName;
  String? firstName;
  String? lastName;
  String? bio;
  String? profileImage;
  String? coverUrl;

  AuthProvider() {
    loadSavedUser();
  }

  // Name and initials displayed in the app.
  String get displayName => buildDisplayName(
    firstName: firstName,
    lastName: lastName,
    userName: userName,
  );

  String get initials => buildInitials(
    firstName: firstName,
    lastName: lastName,
    userName: userName,
  );

  bool get hasProfileImage {
    return profileImage != null && profileImage!.trim().isNotEmpty;
  }

  bool get hasCoverImage {
    return coverUrl != null && coverUrl!.trim().isNotEmpty;
  }

  Future<void> loadSavedUser() async {
    final savedUser = await secureStorage.getUserProfile();
    final token = await secureStorage.getToken();

    userId = savedUser.userId;
    userName = savedUser.userName;
    firstName = savedUser.firstName;
    lastName = savedUser.lastName;
    bio = savedUser.bio;
    profileImage = savedUser.profileImage;
    coverUrl = savedUser.coverUrl;

    if (token != null && token.isNotEmpty) {
      await loadProfileFromApi(token);
      await saveUserToStorage();
    }

    notifyListeners();
  }

  Future<bool> login(LoginRequest request) async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      final result = await authService.login(request);

      if (result.token.isEmpty) {
        errorMessage = 'Token not found';
        return false;
      }

      await secureStorage.saveToken(result.token);

      userId = result.user.userId;
      userName = result.user.userName ?? request.username;
      firstName = result.user.firstName;
      lastName = result.user.lastName;
      bio = result.user.bio;
      profileImage = result.user.profileImage;
      coverUrl = result.user.coverUrl;

      await loadProfileFromApi(result.token);
      await saveUserToStorage();
      return true;
    } on DioException catch (error) {
      errorMessage =
          error.response?.data?['message']?.toString() ?? 'Login failed';
      return false;
    } catch (_) {
      errorMessage = 'Something went wrong';
      return false;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> register(RegisterRequest request) async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      final result = await authService.register(request);

      userId = result.userId;
      userName = result.userName ?? request.username;
      firstName = result.firstName ?? request.firstName;
      lastName = result.lastName ?? request.lastName;
      bio = result.bio;
      coverUrl = result.coverUrl;

      await saveUserToStorage();
      return true;
    } on DioException catch (error) {
      errorMessage =
          error.response?.data?['message']?.toString() ?? 'Registration failed';
      return false;
    } catch (_) {
      errorMessage = 'Something went wrong';
      return false;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> saveUserToStorage() async {
    await secureStorage.saveUserProfile(
      userId: userId,
      userName: userName,
      firstName: firstName,
      lastName: lastName,
      bio: bio,
      profileImage: profileImage,
      coverUrl: coverUrl,
    );
  }

  Future<void> loadProfileFromApi(String token) async {
    try {
      final profile = await authService.me(token);

      if (profile.userId != null) userId = profile.userId;
      if (profile.userName != null) userName = profile.userName;
      if (profile.firstName != null) firstName = profile.firstName;
      if (profile.lastName != null) lastName = profile.lastName;
      bio = profile.bio;
      if (profile.profileImage != null) profileImage = profile.profileImage;
      coverUrl = profile.coverUrl;
    } catch (_) {
      // Keep the saved profile when the server cannot be reached.
    }
  }

  Future<bool> updateProfile({
    required String newUserName,
    required String newFirstName,
    required String newLastName,
    required String newBio,
    String? newProfileImage,
  }) async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      final token = await secureStorage.getToken();

      if (token == null || token.isEmpty) {
        errorMessage = 'Please log in again';
        return false;
      }

      if (userId == null) {
        errorMessage = 'User ID not found';
        return false;
      }

      await authService.updateProfile(
        token: token,
        userId: userId!,
        userName: newUserName,
        firstName: newFirstName,
        lastName: newLastName,
        bio: newBio,
        profileImage: newProfileImage,
      );

      userName = newUserName;
      firstName = newFirstName;
      lastName = newLastName;
      bio = newBio;
      profileImage = newProfileImage;

      await saveUserToStorage();
      return true;
    } on DioException catch (error) {
      errorMessage =
          error.response?.data?['message']?.toString() ??
          'Could not update profile';
      return false;
    } catch (_) {
      errorMessage = 'Something went wrong';
      return false;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> updateCover(String newCoverUrl) async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      final token = await secureStorage.getToken();

      if (token == null || token.isEmpty) {
        errorMessage = 'Please log in again';
        return false;
      }

      if (userId == null) {
        errorMessage = 'User ID not found';
        return false;
      }

      await authService.updateCover(
        token: token,
        userId: userId!,
        coverUrl: newCoverUrl,
      );

      coverUrl = newCoverUrl;
      await saveUserToStorage();
      return true;
    } on DioException catch (error) {
      errorMessage =
          error.response?.data?['message']?.toString() ??
          'Could not update cover photo';
      return false;
    } catch (_) {
      errorMessage = 'Something went wrong';
      return false;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    await secureStorage.logout();

    userId = null;
    userName = null;
    firstName = null;
    lastName = null;
    bio = null;
    profileImage = null;
    coverUrl = null;

    notifyListeners();
  }
}
