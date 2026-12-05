import 'package:flutter/material.dart';
import 'package:flutter_basic/features/posts/widgets/hashtag_text.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('colors hashtags blue and keeps normal text unchanged', () {
    const normalStyle = TextStyle(color: Colors.black);
    final spans = buildHashtagTextSpans(
      'Hello #flutter and #mobile',
      normalStyle: normalStyle,
    ).whereType<TextSpan>().toList();

    expect(spans.map((span) => span.text).join(), 'Hello #flutter and #mobile');
    expect(spans.first.style?.color, Colors.black);
    expect(
      spans.singleWhere((span) => span.text == '#flutter').style?.color,
      hashtagColor,
    );
    expect(
      spans.singleWhere((span) => span.text == '#mobile').style?.color,
      hashtagColor,
    );
  });
}
