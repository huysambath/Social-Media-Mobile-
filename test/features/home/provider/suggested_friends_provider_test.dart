import 'package:flutter_basic/features/friends/models/suggested_friend.dart';
import 'package:flutter_basic/features/friends/providers/suggested_friends_provider.dart';
import 'package:flutter_basic/features/friends/services/suggested_friends_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('loads suggested friends and removes the logged-in user', () async {
    final provider = SuggestedFriendsProvider(
      service: _FakeSuggestedFriendsService(),
    );
    addTearDown(provider.dispose);

    await provider.loadFriends(107);

    expect(provider.friends.map((friend) => friend.id), [14]);
    expect(provider.errorMessage, isNull);
  });
}

class _FakeSuggestedFriendsService extends SuggestedFriendsService {
  @override
  Future<SuggestedFriendList> getUsers({String? search}) async {
    return const SuggestedFriendList(
      users: [
        SuggestedFriend(
          id: 107,
          firstName: 'Heng',
          lastName: 'Yuri',
          userName: 'yuri',
          bio: null,
          profileImage: null,
        ),
        SuggestedFriend(
          id: 14,
          firstName: 'Chit',
          lastName: 'Takeo',
          userName: 'chit123',
          bio: null,
          profileImage: null,
        ),
      ],
      total: 2,
    );
  }
}
