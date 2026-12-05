import 'package:flutter/material.dart';
import 'package:flutter_basic/features/stories/widgets/story_items.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('opens a story when its item is tapped', (tester) async {
    var tapCount = 0;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: StoryItem(
            profileImage: '',
            name: 'Kong Dymond',
            initials: 'KD',
            onTap: () => tapCount++,
          ),
        ),
      ),
    );

    await tester.tap(find.text('Kong Dymond'));

    expect(tapCount, 1);
  });

  testWidgets('uses an inactive ring for a viewed story', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: StoryItem(
            profileImage: '',
            name: 'Viewed User',
            initials: 'VU',
            isViewed: true,
            onTap: () {},
          ),
        ),
      ),
    );

    final ring = tester.widget<Container>(
      find.byWidgetPredicate((widget) {
        if (widget is! Container || widget.decoration is! BoxDecoration) {
          return false;
        }
        final decoration = widget.decoration! as BoxDecoration;
        return decoration.color == const Color(0xFFD1D5DB) &&
            decoration.shape == BoxShape.circle;
      }),
    );
    final decoration = ring.decoration! as BoxDecoration;

    expect(decoration.color, const Color(0xFFD1D5DB));
    expect(decoration.gradient, isNull);
  });
}
