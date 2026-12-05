import 'package:flutter/material.dart';

import 'package:flutter_basic/features/courses/models/course.dart';

/// Progress bar colours, given out by card position like the web version.
const learningProgressColors = [
  Color(0xFFFF863B),
  Color(0xFFFCDE19),
  Color(0xFF2F89F6),
  Color(0xFF16A34A),
  Color(0xFF8B5CF6),
];

/// Holds the courses the reader bought and how far they got.
///
/// Mobile courses come from mock data, so the enrollments live in memory
/// until the courses API is ready.
class EnrollmentProvider extends ChangeNotifier {
  final List<Course> _enrolled = [];
  final Map<String, int> _progressByCourse = {};

  List<Course> get enrolledCourses => List.unmodifiable(_enrolled);

  bool get hasEnrollments => _enrolled.isNotEmpty;

  // Mock courses have no id, so the title is the key.
  bool isEnrolled(Course course) {
    return _enrolled.any((enrolled) => enrolled.title == course.title);
  }

  int progressFor(Course course) {
    return _progressByCourse[course.title] ?? 0;
  }

  /// The colour of the progress bar and the Continue button for one card.
  Color colorForIndex(int index) {
    return learningProgressColors[index % learningProgressColors.length];
  }

  /// Adds the course to My Learning. Returns false when it is already there.
  bool enroll(Course course) {
    if (isEnrolled(course)) return false;

    _enrolled.add(course);
    _progressByCourse[course.title] = 0;
    notifyListeners();

    return true;
  }

  void removeCourse(Course course) {
    _enrolled.removeWhere((enrolled) => enrolled.title == course.title);
    _progressByCourse.remove(course.title);
    notifyListeners();
  }

  void updateProgress(Course course, int progressPercent) {
    if (!isEnrolled(course)) return;

    _progressByCourse[course.title] = progressPercent.clamp(0, 100);
    notifyListeners();
  }
}
