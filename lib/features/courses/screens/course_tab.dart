import 'package:flutter/material.dart';
import 'package:flutter_basic/app/routes/app_routes.dart';
import 'package:flutter_basic/features/courses/data/mock_courses.dart';
import 'package:flutter_basic/features/courses/models/course.dart';
import 'package:flutter_basic/features/courses/providers/enrollment_provider.dart';
import 'package:flutter_basic/features/courses/widgets/course_cards_row.dart';
import 'package:flutter_basic/features/courses/widgets/course_category_selector.dart';
import 'package:flutter_basic/features/courses/widgets/course_search_bar.dart';
import 'package:flutter_basic/features/courses/widgets/course_section_header.dart';
import 'package:flutter_basic/features/courses/widgets/course_view_selector.dart';
import 'package:flutter_basic/features/courses/widgets/learning_course_card.dart';
import 'package:flutter_basic/features/courses/widgets/top_instructors_section.dart';
import 'package:flutter_basic/features/games/screens/game_tab.dart';
import 'package:provider/provider.dart';

class CourseTab extends StatefulWidget {
  const CourseTab();

  @override
  State<CourseTab> createState() => _CourseTabState();
}

class _CourseTabState extends State<CourseTab> {
  final TextEditingController _searchController = TextEditingController();

  int _selectedViewIndex = 0;
  int _selectedCategoryIndex = 0;
  String _searchQuery = '';

  static const _views = ['Courses', 'My Learning', 'Game'];
  static const _categories = [
    'All',
    'Design',
    'Business',
    'Marketing',
    'Office',
    'Science',
    'Language',
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _openCourseDetail(Course course) async {
    final goToMyLearning = await Navigator.pushNamed<bool>(
      context,
      AppRoutes.courseDetail,
      arguments: course,
    );

    if (goToMyLearning == true) _showMyLearning();
  }

  void _showMyLearning() {
    setState(() => _selectedViewIndex = _views.indexOf('My Learning'));
  }

  void _showCourses() {
    setState(() => _selectedViewIndex = 0);
  }

  // Courses left after the category chip and the search box are applied.
  List<Course> get _visibleCourses {
    final category = _categories[_selectedCategoryIndex];
    final query = _searchQuery.trim().toLowerCase();

    return mockCourses.where((course) {
      final matchesCategory = category == 'All' || course.category == category;
      if (!matchesCategory) return false;
      if (query.isEmpty) return true;

      return course.title.toLowerCase().contains(query) ||
          course.category.toLowerCase().contains(query) ||
          course.instructorName.toLowerCase().contains(query);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final selectedView = _views[_selectedViewIndex];
    final isMyLearning = selectedView == 'My Learning';
    final isGame = selectedView == 'Game';

    final enrollment = context.watch<EnrollmentProvider>();
    final isEmptyMyLearning =
        isMyLearning && enrollment.enrolledCourses.isEmpty;

    final header = CourseViewSelector(
      views: _views,
      selectedIndex: _selectedViewIndex,
      onSelected: (index) => setState(() => _selectedViewIndex = index),
    );

    // The empty state has no scrollable content, so it gets the real
    // (bounded) height straight from SafeArea instead of an unbounded
    // scroll view — that's what lets Expanded + Center center it.
    final body = isEmptyMyLearning
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              header,
              const SizedBox(height: 16),
              Expanded(
                child: Center(
                  child: LearningEmptyState(onBrowseCourses: _showCourses),
                ),
              ),
            ],
          )
        : SingleChildScrollView(
            padding: const EdgeInsets.only(bottom: 100),
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                header,
                const SizedBox(height: 16),
                if (isGame)
                  const GameTab()
                else if (isMyLearning)
                  _buildMyLearning()
                else
                  _buildCourseList(),
              ],
            ),
          );

    return ColoredBox(
      color: Colors.white,
      child: SafeArea(bottom: false, child: body),
    );
  }

  // The purchased courses, each with its progress and a Continue button.
  Widget _buildMyLearning() {
    final enrollment = context.watch<EnrollmentProvider>();
    final courses = enrollment.enrolledCourses;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: Column(
        children: [
          for (var index = 0; index < courses.length; index++) ...[
            if (index > 0) const SizedBox(height: 14),
            LearningCourseCard(
              course: courses[index],
              progress: enrollment.progressFor(courses[index]),
              color: enrollment.colorForIndex(index),
              onContinue: () => _openCourseDetail(courses[index]),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildCourseList() {
    final courses = _visibleCourses;
    // The first two are shown as Featured, the rest below the instructors.
    final featured = courses.take(2).toList();
    final rest = courses.skip(2).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CourseCategorySelector(
          categories: _categories,
          selectedIndex: _selectedCategoryIndex,
          onSelected: (index) => setState(() => _selectedCategoryIndex = index),
        ),
        const SizedBox(height: 20),
        CourseSearchBar(
          controller: _searchController,
          onChanged: (value) => setState(() => _searchQuery = value),
        ),
        const SizedBox(height: 16),
        if (courses.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 48),
            child: Text(
              'No courses found.',
              style: TextStyle(color: Color(0xFF6B7280), fontSize: 15),
            ),
          )
        else ...[
          const CourseSectionHeader(title: 'Featured Course'),
          CourseCardsGrid(
            courses: featured,
            onCourseTap: _openCourseDetail,
            onEnrolled: _showMyLearning,
          ),
          const SizedBox(height: 24),
          const TopInstructorsSection(),
          const SizedBox(height: 24),
          if (rest.isNotEmpty) ...[
            const CourseSectionHeader(title: 'All Courses'),
            CourseCardsGrid(
              courses: rest,
              onCourseTap: _openCourseDetail,
              onEnrolled: _showMyLearning,
            ),
          ],
        ],
      ],
    );
  }
}
