import 'package:flutter_basic/features/courses/models/course.dart';

/// Sample courses used until the courses API is ready.
const mockCourses = [
  Course(
    title: 'Photoshop Essentials',
    category: 'Design',
    imagePath: 'assets/images/course/adobe_photoShop.png',
    rating: '4.9',
    price: r'$49.99',
    oldPrice: r'$69.99',
    discountLabel: '28% OFF',
    instructorName: 'Dymond',
    instructorImage: 'assets/images/dymond.png',
    instructorTitle: 'Photo & Visual Design',
    level: 'Beginner',
    students: '12.5K Students',
    about:
        'Retouch photos, cut out subjects cleanly, and build layered '
        'compositions. Everything is taught with real files you can follow '
        'along with, not toy examples.',
    sectionName: 'Foundations',
    sectionCount: '12 Sections',
    lessonCount: '48 Lessons',
    learningPoints: [
      'Work non-destructively with layers',
      'Master selections and masking',
      'Retouch portraits naturally',
      'Export for print and web',
    ],
    lessons: [
      CourseLesson(
        title: 'The Photoshop workspace',
        isPreview: true,
        isLocked: false,
      ),
      CourseLesson(title: 'Layers and masks', duration: '15:00'),
      CourseLesson(title: 'Selections that stick', duration: '18:20'),
      CourseLesson(title: 'Colour correction', duration: '22:10'),
    ],
    studentReviews: [
      CourseReview(
        name: 'Ra Chit',
        avatarPath: 'assets/images/chit.png',
        timeAgo: '2 days ago',
        message:
            '"Best course I\'ve ever taken! The masking lessons are very clear '
            'and easy to follow. I already landed my first freelance project."',
      ),
      CourseReview(
        name: 'Visal',
        avatarPath: 'assets/images/visal.png',
        timeAgo: '1 week ago',
        message:
            '"The non-destructive workflow changed how our whole team edits. '
            'Worth every dollar."',
      ),
      CourseReview(
        name: 'Sokha',
        avatarPath: 'assets/images/profile2.png',
        timeAgo: '2 weeks ago',
        message:
            '"The retouching section is honest about how far you should go. '
            'My portraits stopped looking plastic."',
      ),
      CourseReview(
        name: 'Panha',
        avatarPath: 'assets/images/profile1.png',
        timeAgo: '1 month ago',
        message:
            '"Export settings alone saved me from sending another blurry '
            'banner to a client."',
      ),
    ],
  ),
  Course(
    title: 'Illustrator for Beginners',
    category: 'Design',
    imagePath: 'assets/images/course/adobe_illustactor.png',
    rating: '4.8',
    price: r'$44.99',
    instructorName: 'Ra Chit',
    instructorImage: 'assets/images/chit.png',
    instructorTitle: 'Vector & Identity',
    level: 'Beginner',
    students: '7.3K Students',
    about:
        'Vectors scale forever, which is why every logo lives in Illustrator. '
        'Learn the pen tool properly once and stop fighting it.',
    sectionName: 'Vector Basics',
    sectionCount: '10 Sections',
    lessonCount: '38 Lessons',
    instructorCourses: '6',
    instructorRating: '4.9',
    learningPoints: [
      'Draw confidently with the pen tool',
      'Build a scalable logo',
      'Use shape builder and pathfinder',
      'Prepare files for a client',
    ],
    lessons: [
      CourseLesson(
        title: 'Why vectors matter',
        isPreview: true,
        isLocked: false,
      ),
      CourseLesson(title: 'Taming the pen tool', duration: '25:20'),
      CourseLesson(title: 'Shape builder', duration: '18:40'),
      CourseLesson(title: 'Handing off artwork', duration: '21:00'),
    ],
    studentReviews: [
      CourseReview(
        name: 'Visal',
        avatarPath: 'assets/images/visal.png',
        timeAgo: '6 days ago',
        message:
            '"The pen tool finally makes sense. I stopped avoiding it after '
            'lesson two."',
      ),
      CourseReview(
        name: 'Hengheng',
        avatarPath: 'assets/images/hengheng.png',
        timeAgo: '1 week ago',
        message:
            '"Shape builder replaced about half the things I used to do the '
            'hard way."',
      ),
      CourseReview(
        name: 'Bopha',
        avatarPath: 'assets/images/profile1.png',
        timeAgo: '3 weeks ago',
        message:
            '"I redrew our company logo as a proper vector on the weekend. '
            'Very happy."',
      ),
      CourseReview(
        name: 'Kong Dymond',
        avatarPath: 'assets/images/dymond.png',
        timeAgo: '1 month ago',
        message:
            '"Clear pace and no filler. The handoff lesson is underrated."',
      ),
    ],
  ),
  Course(
    title: 'Product Management',
    category: 'Business',
    imagePath: 'assets/images/course/product_management.png',
    rating: '5.0',
    price: r'$50.99',
    instructorName: 'Lyheng',
    instructorImage: 'assets/images/lyheng.png',
    instructorTitle: 'Product Strategy',
    level: 'Intermediate',
    students: '8.2K Students',
    about:
        'Learn how to take a product from an idea to a shipped feature. '
        'Roadmaps, user interviews, prioritisation, and working with '
        'engineers without stepping on their toes.',
    sectionName: 'Discovery',
    sectionCount: '9 Sections',
    lessonCount: '36 Lessons',
    instructorCourses: '7',
    instructorRating: '4.9',
    learningPoints: [
      'Write a roadmap people actually read',
      'Run useful user interviews',
      'Prioritise with real data',
      'Ship without burning the team',
    ],
    lessons: [
      CourseLesson(
        title: 'What a PM really does',
        isPreview: true,
        isLocked: false,
      ),
      CourseLesson(title: 'Talking to users', duration: '19:40'),
      CourseLesson(title: 'Writing a spec', duration: '24:05'),
      CourseLesson(title: 'Saying no politely', duration: '12:30'),
    ],
    studentReviews: [
      CourseReview(
        name: 'Nham Ey',
        avatarPath: 'assets/images/nham_ey.png',
        timeAgo: '3 days ago',
        message:
            '"The prioritisation framework alone paid for the course. Our '
            'roadmap finally makes sense."',
      ),
      CourseReview(
        name: 'Hengheng',
        avatarPath: 'assets/images/hengheng.png',
        timeAgo: '2 weeks ago',
        message:
            '"Practical and honest. It does not pretend product work is '
            'tidy."',
      ),
      CourseReview(
        name: 'Sokha',
        avatarPath: 'assets/images/profile2.png',
        timeAgo: '2 weeks ago',
        message:
            '"The part about saying no to features is the reason our roadmap '
            'fits on one page now."',
      ),
      CourseReview(
        name: 'Rithy',
        avatarPath: 'assets/images/profile1.png',
        timeAgo: '1 month ago',
        message:
            '"Good balance between discovery and delivery. I use the interview '
            'template every week."',
      ),
    ],
  ),
  Course(
    title: 'Digital Marketing 101',
    category: 'Marketing',
    imagePath: 'assets/images/course/digital_marketing.png',
    rating: '4.6',
    price: r'$34.99',
    oldPrice: r'$44.99',
    discountLabel: '22% OFF',
    instructorName: 'Visal',
    instructorImage: 'assets/images/visal.png',
    instructorTitle: 'Growth Marketing',
    level: 'Beginner',
    students: '6.9K Students',
    about:
        'Find your audience, write copy people finish reading, and measure '
        'whether any of it worked. No jargon, no growth hacking myths.',
    sectionName: 'Channels',
    sectionCount: '8 Sections',
    lessonCount: '30 Lessons',
    instructorCourses: '5',
    instructorRating: '4.7',
    learningPoints: [
      'Pick the right channel first',
      'Write copy that converts',
      'Read an analytics dashboard',
      'Run an honest A/B test',
    ],
    lessons: [
      CourseLesson(
        title: 'Who is your customer',
        isPreview: true,
        isLocked: false,
      ),
      CourseLesson(title: 'Email that gets opened', duration: '16:10'),
      CourseLesson(title: 'Paid ads without waste', duration: '20:35'),
      CourseLesson(title: 'Measuring what matters', duration: '14:55'),
    ],
    studentReviews: [
      CourseReview(
        name: 'Lyheng',
        avatarPath: 'assets/images/lyheng.png',
        timeAgo: '1 week ago',
        message:
            '"Finally someone admits most marketing advice is untested. Good '
            'practical exercises."',
      ),
      CourseReview(
        name: 'Ra Chit',
        avatarPath: 'assets/images/chit.png',
        timeAgo: '2 weeks ago',
        message:
            '"Started measuring one channel properly instead of guessing at '
            'five. Our cost per lead halved."',
      ),
      CourseReview(
        name: 'Mealea',
        avatarPath: 'assets/images/profile2.png',
        timeAgo: '3 weeks ago',
        message:
            '"Plain language, no growth-hacking nonsense. Exactly what I '
            'needed."',
      ),
      CourseReview(
        name: 'Nham Ey',
        avatarPath: 'assets/images/nham_ey.png',
        timeAgo: '1 month ago',
        message:
            '"The customer section made me rewrite our whole landing page."',
      ),
    ],
  ),
  Course(
    title: 'Excel for Business',
    category: 'Office',
    imagePath: 'assets/images/course/excel.png',
    rating: '4.8',
    price: r'$29.99',
    oldPrice: r'$39.99',
    discountLabel: '25% OFF',
    instructorName: 'Nham Ey',
    instructorImage: 'assets/images/nham_ey.png',
    instructorTitle: 'Data & Reporting',
    level: 'Beginner',
    students: '21.4K Students',
    about:
        'Stop copying numbers by hand. Formulas, pivot tables, and charts '
        'that update themselves, taught with real business spreadsheets.',
    sectionName: 'Formulas',
    sectionCount: '11 Sections',
    lessonCount: '44 Lessons',
    instructorCourses: '8',
    instructorRating: '4.8',
    learningPoints: [
      'Write formulas that do not break',
      'Build pivot tables from scratch',
      'Use VLOOKUP and XLOOKUP',
      'Make charts people understand',
    ],
    lessons: [
      CourseLesson(
        title: 'Spreadsheet basics',
        isPreview: true,
        isLocked: false,
      ),
      CourseLesson(title: 'Formulas and references', duration: '22:45'),
      CourseLesson(title: 'Pivot tables', duration: '27:30'),
      CourseLesson(title: 'Charts that inform', duration: '20:10'),
    ],
    studentReviews: [
      CourseReview(
        name: 'Sokha',
        avatarPath: 'assets/images/profile2.png',
        timeAgo: '2 weeks ago',
        message:
            '"Pivot tables used to scare me. Now I build the weekly report in '
            'ten minutes."',
      ),
      CourseReview(
        name: 'Lyheng',
        avatarPath: 'assets/images/lyheng.png',
        timeAgo: '3 weeks ago',
        message:
            '"Lookups and pivot tables explained without the usual jargon. '
            'I stopped copying formulas I did not understand."',
      ),
      CourseReview(
        name: 'Dara',
        avatarPath: 'assets/images/profile1.png',
        timeAgo: '1 month ago',
        message:
            '"The charts lesson fixed every ugly slide in our monthly deck."',
      ),
      CourseReview(
        name: 'Kong Dymond',
        avatarPath: 'assets/images/dymond.png',
        timeAgo: '2 months ago',
        message: '"Worth it for the keyboard shortcuts alone."',
      ),
    ],
  ),
  Course(
    title: 'Microsoft Word Mastery',
    category: 'Office',
    imagePath: 'assets/images/course/word_course.png',
    rating: '4.5',
    price: r'$24.99',
    instructorName: 'Hengheng',
    instructorImage: 'assets/images/hengheng.png',
    instructorTitle: 'Document Design',
    level: 'Beginner',
    students: '9.1K Students',
    about:
        'Styles, templates, and long documents that do not fall apart at page '
        'forty. Everything you wish someone had shown you before your thesis.',
    sectionName: 'Documents',
    sectionCount: '7 Sections',
    lessonCount: '26 Lessons',
    instructorCourses: '4',
    instructorRating: '4.6',
    learningPoints: [
      'Use styles instead of manual formatting',
      'Build a reusable template',
      'Automate tables of contents',
      'Track changes with a team',
    ],
    lessons: [
      CourseLesson(
        title: 'Why styles matter',
        isPreview: true,
        isLocked: false,
      ),
      CourseLesson(title: 'Templates and themes', duration: '14:20'),
      CourseLesson(title: 'Long document survival', duration: '19:35'),
      CourseLesson(title: 'Reviewing together', duration: '11:50'),
    ],
    studentReviews: [
      CourseReview(
        name: 'Ra Chit',
        avatarPath: 'assets/images/chit.png',
        timeAgo: '3 weeks ago',
        message:
            '"My 80 page report stopped breaking every time I edited a '
            'heading."',
      ),
      CourseReview(
        name: 'Bopha',
        avatarPath: 'assets/images/profile2.png',
        timeAgo: '1 month ago',
        message:
            '"Styles and templates saved our team from reformatting every '
            'contract by hand."',
      ),
      CourseReview(
        name: 'Visal',
        avatarPath: 'assets/images/visal.png',
        timeAgo: '1 month ago',
        message:
            '"Mail merge finally clicked. That was two hours a week back."',
      ),
    ],
  ),
  Course(
    title: 'Mathematics Foundations',
    category: 'Science',
    imagePath: 'assets/images/course/math.png',
    rating: '4.9',
    price: r'$39.99',
    instructorName: 'Ra Chit',
    instructorImage: 'assets/images/chit.png',
    instructorTitle: 'Mathematics',
    level: 'Beginner',
    students: '16.8K Students',
    about:
        'Rebuild the foundation properly. Algebra, functions, and geometry '
        'explained in plain language, with the reasoning shown every time.',
    sectionName: 'Algebra',
    sectionCount: '13 Sections',
    lessonCount: '52 Lessons',
    instructorCourses: '12',
    instructorRating: '4.9',
    learningPoints: [
      'Solve equations step by step',
      'Understand functions and graphs',
      'Work with ratios and percentages',
      'Approach word problems calmly',
    ],
    lessons: [
      CourseLesson(
        title: 'Numbers and operations',
        isPreview: true,
        isLocked: false,
      ),
      CourseLesson(title: 'Solving equations', duration: '21:15'),
      CourseLesson(title: 'Functions and graphs', duration: '24:40'),
      CourseLesson(title: 'Geometry basics', duration: '18:05'),
    ],
    studentReviews: [
      CourseReview(
        name: 'Sokha',
        avatarPath: 'assets/images/profile1.png',
        timeAgo: '5 days ago',
        message:
            '"I failed maths in school. This is the first time the reasoning '
            'was actually explained to me."',
      ),
      CourseReview(
        name: 'Hengheng',
        avatarPath: 'assets/images/hengheng.png',
        timeAgo: '2 weeks ago',
        message:
            '"Every step is shown, so you can see where your own answer went '
            'wrong instead of guessing."',
      ),
      CourseReview(
        name: 'Panha',
        avatarPath: 'assets/images/profile1.png',
        timeAgo: '1 month ago',
        message:
            '"The functions and graphs section made university algebra make '
            'sense in hindsight."',
      ),
      CourseReview(
        name: 'Nham Ey',
        avatarPath: 'assets/images/nham_ey.png',
        timeAgo: '2 months ago',
        message: '"Calm, patient teaching. Good for anyone starting over."',
      ),
    ],
  ),
  Course(
    title: 'Biology Basics',
    category: 'Science',
    imagePath: 'assets/images/course/biology.png',
    rating: '4.7',
    price: r'$32.99',
    instructorName: 'Lyheng',
    instructorImage: 'assets/images/lyheng.png',
    instructorTitle: 'Life Sciences',
    level: 'Beginner',
    students: '5.6K Students',
    about:
        'Cells, genetics, and how living systems keep themselves running. '
        'Diagram-heavy and built for people starting from zero.',
    sectionName: 'The Cell',
    sectionCount: '9 Sections',
    lessonCount: '34 Lessons',
    instructorCourses: '5',
    instructorRating: '4.7',
    learningPoints: [
      'Understand cell structure',
      'Follow DNA to protein',
      'Explain photosynthesis clearly',
      'Read a genetics problem',
    ],
    lessons: [
      CourseLesson(title: 'What is a cell', isPreview: true, isLocked: false),
      CourseLesson(title: 'DNA and genes', duration: '23:10'),
      CourseLesson(title: 'Energy in living things', duration: '20:25'),
      CourseLesson(title: 'Inheritance', duration: '17:40'),
    ],
    studentReviews: [
      CourseReview(
        name: 'Nham Ey',
        avatarPath: 'assets/images/nham_ey.png',
        timeAgo: '1 month ago',
        message:
            '"The diagrams do most of the teaching here, and that is exactly '
            'what I needed."',
      ),
      CourseReview(
        name: 'Sokha',
        avatarPath: 'assets/images/profile2.png',
        timeAgo: '3 weeks ago',
        message:
            '"The diagrams do the explaining. I finally remember the cell '
            'cycle without cramming."',
      ),
      CourseReview(
        name: 'Ra Chit',
        avatarPath: 'assets/images/chit.png',
        timeAgo: '1 month ago',
        message: '"Good course for a complete beginner. Nothing is assumed."',
      ),
      CourseReview(
        name: 'Mealea',
        avatarPath: 'assets/images/profile1.png',
        timeAgo: '2 months ago',
        message:
            '"I used this to prepare for my nursing entrance exam and passed."',
      ),
    ],
  ),
  Course(
    title: 'Chemistry Fundamentals',
    category: 'Science',
    imagePath: 'assets/images/course/chemistry_course.png',
    rating: '4.6',
    price: r'$34.99',
    oldPrice: r'$44.99',
    discountLabel: '22% OFF',
    instructorName: 'Kong Dymond',
    instructorImage: 'assets/images/dymond.png',
    instructorTitle: 'Chemistry',
    level: 'Intermediate',
    students: '4.3K Students',
    about:
        'Atoms, bonds, and reactions, with the balancing rules made obvious. '
        'Every concept is tied back to something you can actually observe.',
    sectionName: 'Atoms & Bonds',
    sectionCount: '10 Sections',
    lessonCount: '40 Lessons',
    instructorCourses: '9',
    instructorRating: '4.6',
    learningPoints: [
      'Read the periodic table properly',
      'Balance any equation',
      'Predict bond types',
      'Handle moles without panic',
    ],
    lessons: [
      CourseLesson(title: 'Inside an atom', isPreview: true, isLocked: false),
      CourseLesson(title: 'Ionic and covalent bonds', duration: '22:00'),
      CourseLesson(title: 'Balancing equations', duration: '19:30'),
      CourseLesson(title: 'The mole concept', duration: '25:15'),
    ],
    studentReviews: [
      CourseReview(
        name: 'Hengheng',
        avatarPath: 'assets/images/hengheng.png',
        timeAgo: '2 weeks ago',
        message:
            '"The mole lesson is the one that always lost me. Not this time."',
      ),
      CourseReview(
        name: 'Dara',
        avatarPath: 'assets/images/profile2.png',
        timeAgo: '3 weeks ago',
        message:
            '"Balancing equations stopped being trial and error after the '
            'third lesson."',
      ),
      CourseReview(
        name: 'Lyheng',
        avatarPath: 'assets/images/lyheng.png',
        timeAgo: '1 month ago',
        message:
            '"The periodic table lesson explains the why, not just the what."',
      ),
      CourseReview(
        name: 'Bopha',
        avatarPath: 'assets/images/profile1.png',
        timeAgo: '2 months ago',
        message: '"Lab safety section is short and actually useful."',
      ),
    ],
  ),
  Course(
    title: 'English for Work',
    category: 'Language',
    imagePath: 'assets/images/course/english_course.png',
    rating: '4.8',
    price: r'$27.99',
    oldPrice: r'$37.99',
    discountLabel: '26% OFF',
    instructorName: 'Visal',
    instructorImage: 'assets/images/visal.png',
    instructorTitle: 'Business English',
    level: 'Beginner',
    students: '31.2K Students',
    about:
        'Emails, meetings, and interviews. Practical workplace English with '
        'the phrases native speakers actually use, not textbook sentences.',
    sectionName: 'Speaking',
    sectionCount: '12 Sections',
    lessonCount: '46 Lessons',
    instructorCourses: '10',
    instructorRating: '4.8',
    learningPoints: [
      'Write a clear work email',
      'Speak up in meetings',
      'Handle a job interview',
      'Sound natural on a call',
    ],
    lessons: [
      CourseLesson(
        title: 'Introducing yourself',
        isPreview: true,
        isLocked: false,
      ),
      CourseLesson(title: 'Email that gets replies', duration: '16:45'),
      CourseLesson(title: 'Meeting phrases', duration: '18:30'),
      CourseLesson(title: 'Interview answers', duration: '23:20'),
    ],
    studentReviews: [
      CourseReview(
        name: 'Sokha',
        avatarPath: 'assets/images/profile1.png',
        timeAgo: '4 days ago',
        message:
            '"I used the interview phrases the same week and got the job. '
            'Real thanks for this one."',
      ),
      CourseReview(
        name: 'Ra Chit',
        avatarPath: 'assets/images/chit.png',
        timeAgo: '1 month ago',
        message:
            '"Short lessons I can do on the bus. The email templates are '
            'gold."',
      ),
      CourseReview(
        name: 'Hengheng',
        avatarPath: 'assets/images/hengheng.png',
        timeAgo: '1 month ago',
        message:
            '"My emails are shorter and people reply faster. That is the whole '
            'review."',
      ),
      CourseReview(
        name: 'Panha',
        avatarPath: 'assets/images/profile2.png',
        timeAgo: '2 months ago',
        message:
            '"The meeting phrases gave me the confidence to speak up on calls."',
      ),
    ],
  ),
];
