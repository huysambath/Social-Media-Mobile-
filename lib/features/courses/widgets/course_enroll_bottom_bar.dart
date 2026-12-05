import 'package:flutter_basic/features/courses/models/course.dart';
import 'package:flutter_basic/features/courses/providers/enrollment_provider.dart';
import 'package:flutter_basic/features/courses/widgets/course_checkout_dialog.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class CourseEnrollBottomBar extends StatelessWidget {
  const CourseEnrollBottomBar({required this.course});

  final Course course;

  // Buying here closes the detail screen when the reader asks for My
  // Learning, so the course tab can open that view.
  Future<void> _openCheckout(BuildContext context) async {
    final goToMyLearning = await showCourseCheckoutDialog(
      context,
      course: course,
    );

    if (goToMyLearning && context.mounted) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final isOwned = context.watch<EnrollmentProvider>().isEnrolled(course);

    return Container(
      decoration: const BoxDecoration(
        border: Border(
          top: BorderSide(color: Color.fromARGB(255, 227, 227, 227)),
        ),
        color: Colors.white,
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 10),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            course.price,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Color(0xFF111827),
                              fontSize: 20,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                        if (course.oldPrice != null) ...[
                          const SizedBox(width: 10),
                          Text(
                            course.oldPrice!,
                            style: const TextStyle(
                              color: Color(0xFF9CA3AF),
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              decoration: TextDecoration.lineThrough,
                            ),
                          ),
                        ],
                        const SizedBox(width: 8),
                      ],
                    ),
                    if (course.discountLabel != null) ...[
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: const Color.fromARGB(248, 34, 202, 74),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          course.discountLabel!,
                          style: const TextStyle(
                            color: Color.fromARGB(255, 217, 255, 214),
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 14),
              SizedBox(
                width: 120,
                height: 46,
                child: FilledButton(
                  onPressed: isOwned ? null : () => _openCheckout(context),
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color.fromARGB(255, 45, 122, 255),
                    foregroundColor: Colors.white,
                    disabledBackgroundColor: const Color(0xFFDCFCE7),
                    disabledForegroundColor: const Color(0xFF15803D),
                    padding: EdgeInsets.zero,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    textStyle: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  child: Text(isOwned ? 'Purchased' : 'Buy Now'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
