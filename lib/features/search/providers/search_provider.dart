import 'dart:async';

import 'package:flutter/foundation.dart';

import 'package:flutter_basic/features/friends/models/suggested_friend.dart';
import 'package:flutter_basic/features/friends/services/suggested_friends_service.dart';
import 'package:flutter_basic/features/posts/models/post.dart';
import 'package:flutter_basic/features/posts/services/post_service.dart';

/// Drives the search screen: one text query, searched against users and
/// posts in parallel, with a short debounce so it doesn't hit the API on
/// every keystroke.
class SearchProvider extends ChangeNotifier {
  SearchProvider({
    SuggestedFriendsService? friendsService,
    PostService? postService,
  }) {
    _friendsService = friendsService ?? SuggestedFriendsService();
    _postService = postService ?? PostService();
  }

  late final SuggestedFriendsService _friendsService;
  late final PostService _postService;

  static const _debounceDelay = Duration(milliseconds: 400);
  Timer? _debounce;

  String query = '';
  List<SuggestedFriend> users = [];
  List<Post> posts = [];
  bool isLoading = false;
  String? errorMessage;

  /// Bumped on every search so a slow, stale response can't overwrite a
  /// newer one that already came back.
  int _requestId = 0;

  bool get hasSearched => query.trim().isNotEmpty;

  void onQueryChanged(String value) {
    query = value;
    _debounce?.cancel();

    if (value.trim().isEmpty) {
      _debounce = null;
      isLoading = false;
      errorMessage = null;
      users = [];
      posts = [];
      notifyListeners();
      return;
    }

    _debounce = Timer(_debounceDelay, _runSearch);
    notifyListeners();
  }

  Future<void> _runSearch() async {
    final search = query.trim();
    if (search.isEmpty) return;

    final requestId = ++_requestId;
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      final results = await Future.wait([
        _friendsService.getUsers(search: search),
        _postService.fetchPosts(search: search, perPage: 30),
      ]);

      if (requestId != _requestId) return;

      users = (results[0] as SuggestedFriendList).users;
      posts = results[1] as List<Post>;
    } catch (error) {
      if (requestId != _requestId) return;
      errorMessage = error.toString();
    } finally {
      if (requestId == _requestId) {
        isLoading = false;
        notifyListeners();
      }
    }
  }

  void clear() {
    _debounce?.cancel();
    _debounce = null;
    query = '';
    users = [];
    posts = [];
    isLoading = false;
    errorMessage = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }
}
