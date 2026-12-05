class CourseLesson {
  const CourseLesson({
    required this.title,
    this.duration,
    this.isPreview = false,
    this.isLocked = true,
  });

  final String title;
  final String? duration;
  final bool isPreview;
  final bool isLocked;
}

class CourseReview {
  const CourseReview({
    required this.name,
    required this.avatarPath,
    required this.timeAgo,
    required this.message,
  });

  final String name;
  final String avatarPath;
  final String timeAgo;
  final String message;
}

class Course {
  const Course({
    required this.title,
    required this.category,
    required this.imagePath,
    required this.rating,
    required this.price,
    required this.instructorName,
    required this.instructorImage,
    this.oldPrice,
    this.discountLabel,
    this.level = 'Beginner',
    this.students = '12.5K Students',
    this.about = '',
    this.sectionName = 'Foundations',
    this.sectionCount = '12 Sections',
    this.lessonCount = '48 Lessons',
    this.instructorTitle = '',
    this.instructorCourses = '11',
    this.instructorRating = '4.8',
    this.learningPoints = const [],
    this.lessons = const [],
    this.studentReviews = const [],
  });

  // Shown on the course card.
  final String title;
  final String category;
  final String imagePath;
  final String rating;
  final String price;
  final String instructorName;
  final String instructorImage;
  final String? oldPrice;
  final String? discountLabel;

  // Shown on the detail screen.
  final String level;
  final String students;
  final String about;
  final String sectionName;
  final String sectionCount;
  final String lessonCount;
  final String instructorTitle;
  final String instructorCourses;
  final String instructorRating;
  final List<String> learningPoints;
  final List<CourseLesson> lessons;
  final List<CourseReview> studentReviews;

  bool get hasDiscount => oldPrice != null;

  /// Short review count for the course card, like "(3)".
  String get reviewsLabel => '(${studentReviews.length})';

  /// Full review count for the detail screen, like "(3 reviews)".
  String get reviewCountLabel {
    final count = studentReviews.length;
    if (count == 1) return '(1 review)';

    return '($count reviews)';
  }
}
