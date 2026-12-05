import 'package:flutter_basic/core/models/like_create_request.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('serializes a post reaction', () {
    const request = LikeCreateRequest(
      targetId: 53,
      targetType: 'post',
      reactionType: 'love',
    );

    expect(request.toJson(), {
      'target_id': 53,
      'target_type': 'post',
      'reaction_type': 'love',
    });
  });

  test('serializes a story reaction', () {
    const request = LikeCreateRequest(
      targetId: 42,
      targetType: 'story',
      reactionType: 'wow',
    );

    expect(request.toJson(), {
      'target_id': 42,
      'target_type': 'story',
      'reaction_type': 'wow',
    });
  });
}
