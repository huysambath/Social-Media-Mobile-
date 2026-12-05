import 'package:flutter_basic/features/posts/models/comment.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('reads comment identity aliases from the API', () {
    final comment = Comment.fromJson({
      'comment_id': '42',
      'post_id': 7,
      'content': 'Hello',
      'user': {
        'id': 9,
        'first_name': 'Kong',
        'last_name': 'Dymond',
        'profile_image': '/uploads/dymond.jpg',
      },
    });

    expect(comment.id, 42);
    expect(comment.userId, 9);
    expect(comment.displayName, 'Kong Dymond');
    expect(comment.profileImage, '/uploads/dymond.jpg');
  });
}
