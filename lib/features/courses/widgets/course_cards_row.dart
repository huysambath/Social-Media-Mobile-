import 'package:flutter_basic/features/courses/models/course.dart';
import 'package:flutter_basic/features/courses/providers/enrollment_provider.dart';
import 'package:flutter_basic/features/courses/widgets/course_checkout_dialog.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

/// Lays the given courses out two per row.
class CourseCardsGrid extends StatelessWidget {
  const CourseCardsGrid({
    required this.courses,
    required this.onCourseTap,
    this.onEnrolled,
  });

  final List<Course> courses;
  final ValueChanged<Course> onCourseTap;

  /// Called when the reader asks to open My Learning after buying.
  final VoidCallback? onEnrolled;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          // Step through the list two at a time to build each row.
          for (var index = 0; index < courses.length; index += 2) ...[
            if (index > 0) const SizedBox(height: 14),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: CourseCard(
                    course: courses[index],
                    onTap: () => onCourseTap(courses[index]),
                    onEnrolled: onEnrolled,
                  ),
                ),
                const SizedBox(width: 14),
                // The last row can be a single course, so leave a gap.
                if (index + 1 < courses.length)
                  Expanded(
                    child: CourseCard(
                      course: courses[index + 1],
                      onTap: () => onCourseTap(courses[index + 1]),
                      onEnrolled: onEnrolled,
                    ),
                  )
                else
                  const Expanded(child: SizedBox()),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class CourseCard extends StatelessWidget {
  const CourseCard({
    required this.course,
    required this.onTap,
    this.onEnrolled,
  });

  final Course course;
  final VoidCallback onTap;
  final VoidCallback? onEnrolled;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  ClipRRect(
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(8),
                    ),
                    child: Image.asset(
                      course.imagePath,
                      height: 96,
                      width: double.infinity,
                      fit: BoxFit.cover,
                    ),
                  ),
                  if (course.discountLabel != null)
                    Positioned(
                      top: 8,
                      left: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: const Color.fromARGB(255, 91, 176, 5),
                          borderRadius: BorderRadius.circular(5),
                        ),
                        child: Text(
                          course.discountLabel!,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 8,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                  Positioned(
                    bottom: -12,
                    left: 10,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(5),
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                      ),
                      child: Text(
                        course.category,
                        style: const TextStyle(
                          color: Color(0xFF2563FF),
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 20, 12, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 10,
                          backgroundImage: AssetImage(course.instructorImage),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            course.instructorName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Color(0xFF4B5563),
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          course.students,
                          style: const TextStyle(
                            color: Color(0xFF111827),
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 5),
                    Text(
                      course.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Color(0xFF111827),
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Row(
                      children: [
                        const Icon(
                          LucideIcons.star,
                          color: Color(0xFFFFB800),
                          size: 14,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          course.rating,
                          style: const TextStyle(
                            color: Color(0xFF111827),
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            course.reviewsLabel,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Color(0xFF8B95A7),
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        if (course.oldPrice != null) ...[
                          const SizedBox(width: 8),
                          Text(
                            course.oldPrice!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Color(0xFF9CA3AF),
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              decoration: TextDecoration.lineThrough,
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Text(
                          course.price,
                          style: const TextStyle(
                            color: Color(0xFF111827),
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const Spacer(),
                        _BuyButton(course: course, onEnrolled: onEnrolled),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Opens checkout for a course, or says so when it is already owned.
class _BuyButton extends StatelessWidget {
  const _BuyButton({required this.course, this.onEnrolled});

  final Course course;
  final VoidCallback? onEnrolled;

  Future<void> _openCheckout(BuildContext context) async {
    final goToMyLearning = await showCourseCheckoutDialog(
      context,
      course: course,
    );

    if (goToMyLearning) onEnrolled?.call();
  }

  @override
  Widget build(BuildContext context) {
    final isOwned = context.watch<EnrollmentProvider>().isEnrolled(course);

    if (isOwned) {
      return Container(
        height: 25,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: const Color(0xFFDCFCE7),
          borderRadius: BorderRadius.circular(8),
        ),
        child: const Text(
          'Owned',
          style: TextStyle(
            color: Color(0xFF15803D),
            fontSize: 10,
            fontWeight: FontWeight.w800,
          ),
        ),
      );
    }

    return Material(
      color: const Color.fromARGB(255, 57, 130, 255),
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        onTap: () => _openCheckout(context),
        borderRadius: BorderRadius.circular(8),
        child: Container(
          height: 25,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          alignment: Alignment.center,
          child: const Text(
            'Buying',
            style: TextStyle(
              color: Colors.white,
              fontSize: 10,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ),
    );
  }
}
