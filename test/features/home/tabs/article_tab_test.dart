import 'package:flutter/material.dart';
import 'package:flutter_basic/features/articles/screens/article_tab.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('article screen shows and updates its main controls', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: ArticleTab())),
    );

    expect(find.byType(SingleChildScrollView), findsOneWidget);
    expect(
      find.byWidgetPredicate(
        (widget) => widget is ColoredBox && widget.color == Colors.white,
      ),
      findsOneWidget,
    );

    final articleCards = find.byWidgetPredicate((widget) {
      if (widget is! Container || widget.decoration is! BoxDecoration) {
        return false;
      }
      final decoration = widget.decoration! as BoxDecoration;
      return decoration.borderRadius == BorderRadius.circular(12) &&
          decoration.boxShadow?.isNotEmpty == true;
    });
    expect(articleCards, findsNWidgets(3));

    final searchField = find.byType(TextField);
    final createButton = find.widgetWithText(FilledButton, 'Create');
    final shareButtons = find.byTooltip('Share article');

    expect(searchField, findsOneWidget);
    expect(createButton, findsOneWidget);
    expect(shareButtons, findsNWidgets(3));
    expect(find.text('Popular'), findsOneWidget);
    expect(
      find.text('10 most frequently used AI prompts by programmers'),
      findsNWidgets(3),
    );
    expect(find.textContaining('min read'), findsNothing);
    expect(tester.takeException(), isNull);

    await tester.tap(createButton);
    await tester.pump();
    expect(find.text('Create article'), findsNothing);

    await tester.tap(shareButtons.first);
    await tester.pump();
    expect(find.text('Share article'), findsNothing);

    await tester.tap(find.text('Code Life').first);
    await tester.tap(find.text('Latest'));
    await tester.pump();

    await tester.enterText(searchField, 'JavaScript');
    await tester.pump();

    expect(find.text('JavaScript'), findsNWidgets(2));
    expect(find.text('HTML'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
