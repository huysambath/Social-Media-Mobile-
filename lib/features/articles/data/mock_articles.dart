import 'package:flutter_basic/features/articles/models/article.dart';
import 'package:flutter_basic/features/articles/models/article_comment.dart';
import 'package:flutter_basic/features/articles/models/article_section.dart';

/// The writers the reader follows, used by the "Following" category.
const mockFollowedAuthors = {'Kong Dymond', 'Visal', 'Lyheng', 'Chit'};

/// Tags that belong under the "Code Life" category.
const mockCodeLifeTags = {'code life', 'career', 'testing', 'git'};

/// Sample articles used until the articles API is ready.
const mockArticles = [
  Article(
    title: '10 most frequently used AI prompts by programmers',
    description:
        "AI will give you a piece of code, but it will most likely not "
        "conform to your project standards: it doesn't use BigDecimal",
    imagePath: 'assets/images/html.png',
    tag: 'HTML',
    views: '12.4k',
    likes: '843',
    comments: '67',
    authorName: 'Huysambath',
    authorAvatarPath: 'assets/images/bath.png',
    publishedDate: 'May 20, 2024',
    publishedIso: '2024-05-20',
    readTime: '8 min read',
    sections: [
      ArticleSection(
        title: 'Explain Code',
        body:
            'One of the most useful ways to work with AI is asking it to '
            'explain unfamiliar code. Paste a function or a small file and '
            'ask for a clear explanation of what each part does.',
        code: 'function sum(a, b) { return a + b; }',
      ),
      ArticleSection(
        title: 'Refactor Code',
        body:
            'Ask AI to simplify code while keeping the same behavior. '
            'Include your project rules so the result follows your naming, '
            'formatting, and error handling style.',
      ),
      ArticleSection(
        title: 'Find Bugs',
        body:
            'Share the smallest code example that shows the problem. '
            'Explain what you expected and what happened so the response '
            'can focus on the real cause.',
      ),
      ArticleSection(
        title: 'Write Tests',
        body:
            'Ask for simple tests that cover normal results, invalid input, '
            'and edge cases. Always read the tests and confirm they match '
            'the intended behavior.',
      ),
      ArticleSection(
        title: 'Optimize Performance',
        body:
            'Measure the slow part first, then ask for focused improvements. '
            'This keeps optimization practical and avoids making working '
            'code harder to understand.',
      ),
    ],
    commentList: [
      ArticleComment(
        name: 'Kong Dymond',
        avatarPath: 'assets/images/dymond.png',
        timeAgo: '2 hours ago',
        message:
            'This explanation is clear and easy to follow. The examples are '
            'very helpful.',
        likes: 12,
      ),
      ArticleComment(
        name: 'Sokha',
        timeAgo: '5 hours ago',
        message: 'Thank you for sharing these useful prompts!',
        likes: 5,
      ),
    ],
  ),
  Article(
    title: 'Async and await patterns that keep your code readable',
    description:
        'Callbacks turned into promises, promises turned into async/await. '
        'Here is how to use it without hiding your errors.',
    imagePath: 'assets/images/js.png',
    tag: 'JavaScript',
    views: '9.8k',
    likes: '612',
    comments: '41',
    authorName: 'Kong Dymond',
    authorAvatarPath: 'assets/images/dymond.png',
    publishedDate: 'June 2, 2024',
    publishedIso: '2024-06-02',
    readTime: '6 min read',
    sections: [
      ArticleSection(
        title: 'Await one thing at a time',
        body:
            'Awaiting inside a loop runs your requests one after another. '
            'That is fine when each step needs the previous result, and slow '
            'when it does not.',
        code: 'const users = await Promise.all(ids.map(fetchUser));',
      ),
      ArticleSection(
        title: 'Always handle the rejection',
        body:
            'An async function that throws returns a rejected promise. If '
            'nobody awaits it, the error disappears silently. Wrap the call '
            'in try/catch or attach a .catch handler.',
      ),
      ArticleSection(
        title: 'Keep the async part small',
        body:
            'Put the network call in its own function and keep the logic '
            'around it synchronous. Synchronous code is far easier to test.',
      ),
    ],
    commentList: [
      ArticleComment(
        name: 'Visal',
        avatarPath: 'assets/images/visal.png',
        timeAgo: '1 hour ago',
        message: 'The Promise.all tip alone cut my load time in half.',
        likes: 18,
      ),
      ArticleComment(
        name: 'Lyheng',
        avatarPath: 'assets/images/lyheng.png',
        timeAgo: '3 hours ago',
        message: 'Good reminder about silent rejections. I got burned by that.',
        likes: 7,
      ),
    ],
  ),
  Article(
    title: 'Flexbox or Grid: choosing the right layout tool',
    description:
        'Both can build the same layout. Picking the one that matches your '
        'content saves you a pile of workarounds later.',
    imagePath: 'assets/images/image_in_class.png',
    tag: 'CSS',
    views: '15.2k',
    likes: '1.1k',
    comments: '88',
    authorName: 'Visal',
    authorAvatarPath: 'assets/images/visal.png',
    publishedDate: 'April 14, 2024',
    publishedIso: '2024-04-14',
    readTime: '7 min read',
    sections: [
      ArticleSection(
        title: 'One direction means Flexbox',
        body:
            'A row of buttons, a nav bar, a card footer. When items flow in a '
            'single line and their sizes come from their content, Flexbox is '
            'the simpler answer.',
        code: 'display: flex; gap: 12px; align-items: center;',
      ),
      ArticleSection(
        title: 'Two directions mean Grid',
        body:
            'When rows and columns both matter, Grid lets you describe the '
            'whole shape at once instead of nesting containers.',
      ),
      ArticleSection(
        title: 'You can use both',
        body:
            'A Grid page holding Flexbox cards is very common. They are not '
            'competitors, they solve different problems.',
      ),
    ],
    commentList: [
      ArticleComment(
        name: 'Chit',
        avatarPath: 'assets/images/chit.png',
        timeAgo: '4 hours ago',
        message: 'I finally stopped nesting five divs for every layout.',
        likes: 24,
      ),
      ArticleComment(
        name: 'Sophea',
        timeAgo: '1 day ago',
        message: 'Would love a follow up on subgrid.',
        likes: 3,
      ),
    ],
  ),
  Article(
    title: 'State management in Flutter without the confusion',
    description:
        'setState, Provider, Riverpod, Bloc. Start from the problem you have '
        'instead of the package everyone talks about.',
    imagePath: 'assets/images/kaifin_logo.png',
    tag: 'Flutter',
    views: '20.1k',
    likes: '1.6k',
    comments: '132',
    authorName: 'Huysambath',
    authorAvatarPath: 'assets/images/bath.png',
    publishedDate: 'July 8, 2024',
    publishedIso: '2024-07-08',
    readTime: '10 min read',
    sections: [
      ArticleSection(
        title: 'Start with setState',
        body:
            'If the state lives in one widget and dies with it, setState is '
            'the right tool. A checkbox does not need a package.',
      ),
      ArticleSection(
        title: 'Move up when sharing',
        body:
            'The moment two screens need the same data, lift it into a '
            'ChangeNotifier and read it with Provider. Widgets stay simple '
            'and the data has one home.',
        code: 'final auth = context.watch<AuthProvider>();',
      ),
      ArticleSection(
        title: 'Do not rebuild the world',
        body:
            'watch rebuilds on every change, read does not. Use read inside '
            'callbacks and watch only where the UI truly depends on the value.',
      ),
    ],
    commentList: [
      ArticleComment(
        name: 'Hengheng',
        avatarPath: 'assets/images/hengheng.png',
        timeAgo: '30 minutes ago',
        message: 'The read vs watch rule finally clicked for me. Thanks!',
        likes: 31,
      ),
      ArticleComment(
        name: 'Nham Ey',
        avatarPath: 'assets/images/nham_ey.png',
        timeAgo: '6 hours ago',
        message: 'Nice that you started with setState instead of a package.',
        likes: 14,
      ),
    ],
  ),
  Article(
    title: 'Writing HTTP handlers in Go that are easy to test',
    description:
        'Keep the handler thin, push the work into a service, and your tests '
        'stop needing a database.',
    imagePath: 'assets/images/image.png',
    tag: 'Go',
    views: '7.6k',
    likes: '498',
    comments: '29',
    authorName: 'Lyheng',
    authorAvatarPath: 'assets/images/lyheng.png',
    publishedDate: 'March 30, 2024',
    publishedIso: '2024-03-30',
    readTime: '9 min read',
    sections: [
      ArticleSection(
        title: 'Handlers read and reply, nothing else',
        body:
            'A handler should parse the request, call one service method, and '
            'turn the result into a response. Business rules do not belong '
            'here.',
        code: 'id, err := strconv.Atoi(c.Params("id"))',
      ),
      ArticleSection(
        title: 'Depend on an interface',
        body:
            'When the handler holds a service interface instead of a concrete '
            'struct, your test can pass a fake and skip the database entirely.',
      ),
      ArticleSection(
        title: 'Return errors the client can use',
        body:
            'A 400 with a clear message saves hours of guessing. Reserve 500 '
            'for real failures on your side.',
      ),
    ],
    commentList: [
      ArticleComment(
        name: 'Kong Dymond',
        avatarPath: 'assets/images/dymond.png',
        timeAgo: '2 days ago',
        message: 'The interface trick made my handler tests run in seconds.',
        likes: 9,
      ),
      ArticleComment(
        name: 'Rithy',
        timeAgo: '3 days ago',
        message: 'More Go content please.',
        likes: 2,
      ),
    ],
  ),
  Article(
    title: 'How I review code without slowing the team down',
    description:
        'A review is a conversation, not a gate. Small habits keep pull '
        'requests moving and still catch real problems.',
    imagePath: 'assets/images/img_cover.png',
    tag: 'Code Life',
    views: '11.3k',
    likes: '927',
    comments: '76',
    authorName: 'Chit',
    authorAvatarPath: 'assets/images/chit.png',
    publishedDate: 'May 5, 2024',
    publishedIso: '2024-05-05',
    readTime: '5 min read',
    sections: [
      ArticleSection(
        title: 'Read the description first',
        body:
            'Knowing what the change is meant to do tells you whether the '
            'code actually does it. Without that, you are only checking style.',
      ),
      ArticleSection(
        title: 'Separate must-fix from nice-to-have',
        body:
            'Say plainly which comments block the merge. A reviewer who marks '
            'everything as critical gets ignored.',
      ),
      ArticleSection(
        title: 'Approve when it is good enough',
        body:
            'Perfect is not the bar. Working, readable, and safe to change is '
            'the bar.',
      ),
    ],
    commentList: [
      ArticleComment(
        name: 'Visal',
        avatarPath: 'assets/images/visal.png',
        timeAgo: '8 hours ago',
        message: 'Marking must-fix vs nit changed our whole review culture.',
        likes: 42,
      ),
      ArticleComment(
        name: 'Dara',
        timeAgo: '2 days ago',
        message: 'Needed this today.',
        likes: 6,
      ),
    ],
  ),
  Article(
    title: 'Database indexes explained with real query plans',
    description:
        'An index is not magic. Read the plan, see the scan, and you will '
        'know exactly which column to index.',
    imagePath: 'assets/images/water.png',
    tag: 'Database',
    views: '13.7k',
    likes: '1.0k',
    comments: '54',
    authorName: 'Nham Ey',
    authorAvatarPath: 'assets/images/nham_ey.png',
    publishedDate: 'February 18, 2024',
    publishedIso: '2024-02-18',
    readTime: '11 min read',
    sections: [
      ArticleSection(
        title: 'Look at the plan before guessing',
        body:
            'EXPLAIN ANALYZE tells you what the database really did. A '
            'sequential scan on a large table is your signal.',
        code: 'EXPLAIN ANALYZE SELECT * FROM tbl_posts WHERE user_id = 1;',
      ),
      ArticleSection(
        title: 'Index the column you filter on',
        body:
            'WHERE, JOIN, and ORDER BY columns are the candidates. Indexing '
            'a column you never filter on only slows down your writes.',
      ),
      ArticleSection(
        title: 'Order matters in a composite index',
        body:
            'An index on (user_id, created_at) helps a query filtering by '
            'user_id. The reverse order does not.',
      ),
    ],
    commentList: [
      ArticleComment(
        name: 'Huysambath',
        avatarPath: 'assets/images/bath.png',
        timeAgo: '1 day ago',
        message: 'The composite order explanation is the clearest I have read.',
        likes: 27,
      ),
      ArticleComment(
        name: 'Panha',
        timeAgo: '4 days ago',
        message: 'Saved. Going to try this on our slow query tomorrow.',
        likes: 11,
      ),
    ],
  ),
  Article(
    title: 'The Git commands you actually need day to day',
    description:
        'You can do almost everything with about eight commands. The rest is '
        'for the day something goes wrong.',
    imagePath: 'assets/images/course_discound.png',
    tag: 'Git',
    views: '18.9k',
    likes: '1.4k',
    comments: '95',
    authorName: 'Hengheng',
    authorAvatarPath: 'assets/images/hengheng.png',
    publishedDate: 'January 22, 2024',
    publishedIso: '2024-01-22',
    readTime: '6 min read',
    sections: [
      ArticleSection(
        title: 'status, add, commit',
        body:
            'Check what changed, stage what you meant to change, describe it '
            'in one clear sentence. That is most of your day.',
        code: 'git add -p',
      ),
      ArticleSection(
        title: 'Undo without panic',
        body:
            'git restore throws away local edits, git reset --soft keeps them '
            'while undoing the commit. Knowing the difference saves work.',
      ),
      ArticleSection(
        title: 'Branch names are messages too',
        body: 'fix/login-timeout tells your team more than patch-3 ever will.',
      ),
    ],
    commentList: [
      ArticleComment(
        name: 'Chit',
        avatarPath: 'assets/images/chit.png',
        timeAgo: '5 hours ago',
        message: 'git add -p is the one I wish I learned earlier.',
        likes: 35,
      ),
      ArticleComment(
        name: 'Sokha',
        timeAgo: '1 week ago',
        message: 'Short and practical. More like this.',
        likes: 8,
      ),
    ],
  ),
  Article(
    title: 'What junior developers get wrong about code reviews',
    description:
        'Feedback on your code is not feedback on you. Reading it that way '
        'is the fastest way to grow.',
    imagePath: 'assets/images/profile_cover.png',
    tag: 'Career',
    views: '22.5k',
    likes: '2.1k',
    comments: '164',
    authorName: 'Huysambath',
    authorAvatarPath: 'assets/images/bath.png',
    publishedDate: 'August 1, 2024',
    publishedIso: '2024-08-01',
    readTime: '7 min read',
    sections: [
      ArticleSection(
        title: 'Ask why, not who',
        body:
            'When a comment surprises you, ask for the reasoning. You either '
            'learn something or you surface a misunderstanding. Both are wins.',
      ),
      ArticleSection(
        title: 'Small pull requests get better reviews',
        body:
            'A 60 line change gets read carefully. A 900 line change gets a '
            'thumbs up and nobody actually looked.',
      ),
      ArticleSection(
        title: 'Review other people too',
        body:
            'Reading someone else code is how you learn the codebase faster '
            'than any onboarding document.',
      ),
    ],
    commentList: [
      ArticleComment(
        name: 'Lyheng',
        avatarPath: 'assets/images/lyheng.png',
        timeAgo: '12 hours ago',
        message: 'The small PR point is so true. Big ones just get approved.',
        likes: 58,
      ),
      ArticleComment(
        name: 'Mealea',
        timeAgo: '2 days ago',
        message: 'I needed to hear the first one. Thank you.',
        likes: 19,
      ),
    ],
  ),
  Article(
    title: 'Writing tests that survive a refactor',
    description:
        'If renaming a private method breaks twenty tests, the tests were '
        'checking the wrong thing.',
    imagePath: 'assets/images/image-removebg-preview.png',
    tag: 'Testing',
    views: '8.4k',
    likes: '736',
    comments: '38',
    authorName: 'Kong Dymond',
    authorAvatarPath: 'assets/images/dymond.png',
    publishedDate: 'June 25, 2024',
    publishedIso: '2024-06-25',
    readTime: '8 min read',
    sections: [
      ArticleSection(
        title: 'Test behavior, not structure',
        body:
            'Assert on what the user or caller sees. Internal helpers should '
            'be free to change without touching a single test.',
        code: 'expect(cart.total, 25.00);',
      ),
      ArticleSection(
        title: 'One reason to fail',
        body:
            'When a test fails, its name should already tell you what broke. '
            'If it checks five things, it tells you nothing.',
      ),
      ArticleSection(
        title: 'Mock the edges only',
        body:
            'Replace the network and the clock. Mocking your own classes just '
            'means the test verifies your mocks.',
      ),
    ],
    commentList: [
      ArticleComment(
        name: 'Nham Ey',
        avatarPath: 'assets/images/nham_ey.png',
        timeAgo: '3 hours ago',
        message: 'Mock the edges only. Writing that on the team wall.',
        likes: 22,
      ),
      ArticleComment(
        name: 'Bopha',
        timeAgo: '5 days ago',
        message: 'Our suite breaks on every refactor. This explains why.',
        likes: 13,
      ),
    ],
  ),
];
