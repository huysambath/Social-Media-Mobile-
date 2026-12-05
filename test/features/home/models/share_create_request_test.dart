import 'package:flutter_basic/features/posts/models/share_create_request.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('trims the share caption for the API', () {
    const request = ShareCreateRequest(caption: '  Worth sharing  ');

    expect(request.toJson(), {'caption': 'Worth sharing'});
  });

  test('allows sharing without a caption', () {
    const request = ShareCreateRequest(caption: '   ');

    expect(request.toJson(), {'caption': ''});
  });
}
