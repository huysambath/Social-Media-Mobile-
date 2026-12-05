import 'package:flutter_basic/features/courses/models/course.dart';
import 'package:flutter/material.dart';
import 'package:flutter_basic/features/courses/widgets/student_review_card.dart';

class CourseReviewsSection extends StatelessWidget {
  const CourseReviewsSection({required this.course});

  final Course course;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Student Reviews',
          style: TextStyle(
            color: Color(0xFF111827),
            fontSize: 22,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Text(
              course.rating,
              style: const TextStyle(
                color: Color(0xFF111827),
                fontSize: 16,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(width: 8),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (var index = 0; index < 5; index++)
                  const Icon(
                    Icons.star_rounded,
                    color: Color(0xFFFFA000),
                    size: 18,
                  ),
              ],
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                course.reviewCountLabel,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Color(0xFF4B5563),
                  fontSize: 14,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ),
            TextButton(
              onPressed: () {},
              style: TextButton.styleFrom(
                padding: const EdgeInsets.only(left: 8),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: const Text(
                'See all',
                style: TextStyle(
                  color: Color.fromARGB(255, 66, 125, 250),
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        StudentReviewCard(reviews: course.studentReviews),
      ],
    );
  }
}
