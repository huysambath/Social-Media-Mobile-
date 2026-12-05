import 'package:flutter/foundation.dart';
import 'package:flutter_basic/features/friends/models/suggested_friend.dart';
import 'package:flutter_basic/features/friends/services/suggested_friends_service.dart';

class SuggestedFriendsProvider extends ChangeNotifier {
  SuggestedFriendsProvider({SuggestedFriendsService? service}) {
    _service = service ?? SuggestedFriendsService();
  }

  late final SuggestedFriendsService _service;

  List<SuggestedFriend> friends = [];
  bool isLoading = false;
  String? errorMessage;
  int? _loadedForUserId;

  Future<void> loadFriends(int currentUserId, {bool force = false}) async {
    if (isLoading) return;
    if (!force && _loadedForUserId == currentUserId) return;

    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      final result = await _service.getUsers();
      friends = result.users
          .where((user) => user.id != currentUserId)
          .toList(growable: false);
      _loadedForUserId = currentUserId;
    } catch (error) {
      errorMessage = error.toString();
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  void clearFriends() {
    friends = [];
    isLoading = false;
    errorMessage = null;
    _loadedForUserId = null;
    notifyListeners();
  }
}
