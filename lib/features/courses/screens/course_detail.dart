import 'package:flutter/material.dart';
import 'package:flutter_basic/features/courses/models/course.dart';
import 'package:flutter_basic/features/courses/widgets/course_about_card.dart';
import 'package:flutter_basic/features/courses/widgets/course_content_card.dart';
import 'package:flutter_basic/features/courses/widgets/course_enroll_bottom_bar.dart';
import 'package:flutter_basic/features/courses/widgets/course_preview.dart';
import 'package:flutter_basic/features/courses/widgets/course_reviews_section.dart';
import 'package:flutter_basic/features/courses/widgets/course_summary_card.dart';
import 'package:flutter_basic/features/courses/widgets/instructor_profile_card.dart';
import 'package:flutter_basic/features/courses/widgets/what_you_will_learn_card.dart';

class CourseDetail extends StatelessWidget {
  const CourseDetail({required this.course});

  final Course course;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7FAFF),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF7FAFF),
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: Color(0xFF111827),
            size: 22,
          ),
        ),
        title: const Text(
          'Course Details',
          style: TextStyle(
            color: Color(0xFF111827),
            fontSize: 18,
            fontWeight: FontWeight.w800,
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 132),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CoursePreview(imagePath: course.imagePath),
            const SizedBox(height: 16),
            CourseSummaryCard(course: course),
            const SizedBox(height: 16),
            CourseContentCard(course: course),
            const SizedBox(height: 16),
            CourseAboutCard(about: course.about),
            const SizedBox(height: 16),
            WhatYouWillLearnCard(points: course.learningPoints),
            const SizedBox(height: 16),
            InstructorProfileCard(course: course),
            const SizedBox(height: 16),
            CourseReviewsSection(course: course),
          ],
        ),
      ),
      bottomNavigationBar: CourseEnrollBottomBar(course: course),
    );
  }
}
