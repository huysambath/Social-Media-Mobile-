import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:flutter_basic/features/courses/providers/enrollment_provider.dart';
import 'package:flutter_basic/features/courses/screens/course_tab.dart';

void main() {
  testWidgets('course tab does not show a course app bar', (tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => EnrollmentProvider(),
        child: const MaterialApp(home: CourseTab()),
      ),
    );

    expect(find.text('Course'), findsNothing);
    expect(find.text('Courses'), findsOneWidget);
    expect(find.text('Studying'), findsNothing);
  });
}
