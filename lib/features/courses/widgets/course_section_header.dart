import 'package:flutter/material.dart';

/// Displays a heading for a course-tab section.
class CourseSectionHeader extends StatelessWidget {
  const CourseSectionHeader({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      child: Text(
        title,
        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
      ),
    );
  }
}
