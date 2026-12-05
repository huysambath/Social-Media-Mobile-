import 'package:flutter/material.dart';
import 'package:flutter_basic/features/courses/widgets/course_section_header.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

/// Displays the course tab's featured instructors.
class TopInstructorsSection extends StatelessWidget {
  const TopInstructorsSection();

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CourseSectionHeader(title: 'Top Instructor'),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _InstructorCard(
                  imagePath: 'assets/images/dymond.png',
                  name: 'Dymond',
                  role: 'Fontend',
                  courses: '11',
                  rating: '4.8',
                ),
                SizedBox(width: 12),
                _InstructorCard(
                  imagePath: 'assets/images/bath.png',
                  name: 'Sambath',
                  role: 'UX/UI',
                  courses: '8',
                  rating: '4.9',
                ),
                SizedBox(width: 12),
                _InstructorCard(
                  imagePath: 'assets/images/hengheng.png',
                  name: 'Heng Heng',
                  role: 'Backend Developer',
                  courses: '6',
                  rating: '4.7',
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _InstructorCard extends StatefulWidget {
  const _InstructorCard({
    required this.imagePath,
    required this.name,
    required this.role,
    required this.courses,
    required this.rating,
  });

  final String imagePath;
  final String name;
  final String role;
  final String courses;
  final String rating;

  @override
  State<_InstructorCard> createState() => _InstructorCardState();
}

class _InstructorCardState extends State<_InstructorCard> {
  bool isFollowing = false;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 138,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0), width: 1.2),
      ),
      child: Column(
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              CircleAvatar(
                radius: 34,
                backgroundImage: AssetImage(widget.imagePath),
              ),
              Positioned(
                right: -2,
                bottom: 2,
                child: Container(
                  width: 20,
                  height: 20,
                  decoration: BoxDecoration(
                    color: const Color.fromARGB(255, 57, 130, 255),
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 2),
                  ),
                  child: const Icon(
                    LucideIcons.badgeCheck,
                    color: Colors.white,
                    size: 11,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            widget.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Color(0xFF111827),
              fontSize: 15,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            widget.role,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Color(0xFF8B95A7),
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                LucideIcons.bookOpen,
                color: Color(0xFF2563FF),
                size: 13,
              ),
              const SizedBox(width: 4),
              Text(
                widget.courses,
                style: const TextStyle(
                  color: Color(0xFF111827),
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(width: 10),
              const Icon(LucideIcons.star, color: Color(0xFFFFB800), size: 13),
              const SizedBox(width: 4),
              Text(
                widget.rating,
                style: const TextStyle(
                  color: Color(0xFF111827),
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            height: 30,
            child: OutlinedButton(
              onPressed: () => setState(() => isFollowing = !isFollowing),
              style: OutlinedButton.styleFrom(
                backgroundColor: isFollowing
                    ? const Color.fromARGB(255, 57, 130, 255)
                    : Colors.transparent,
                foregroundColor: isFollowing
                    ? Colors.white
                    : const Color.fromARGB(255, 57, 130, 255),
                side: const BorderSide(
                  color: Color.fromARGB(255, 57, 130, 255),
                  width: 1.2,
                ),
                padding: EdgeInsets.zero,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: Text(
                isFollowing ? 'Following' : 'Follow',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
