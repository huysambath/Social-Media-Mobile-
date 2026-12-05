import 'package:flutter/material.dart';
import 'package:flutter_basic/features/posts/models/post.dart';
import 'package:flutter_basic/features/posts/models/post_share.dart';
import 'package:flutter_basic/features/posts/models/share_create_request.dart';
import 'package:flutter_basic/features/posts/providers/post_provider.dart';
import 'package:flutter_basic/features/posts/providers/save_provider.dart';
import 'package:flutter_basic/features/posts/services/share_service.dart';
import 'package:flutter_basic/features/posts/widgets/post_actions_row.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

void main() {
  testWidgets('save icon is placed at the far right of post actions', (
    tester,
  ) async {
    final postProvider = PostProvider();
    addTearDown(postProvider.dispose);

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: postProvider),
          ChangeNotifierProvider(create: (_) => SaveProvider()),
        ],
        child: const MaterialApp(
          home: Scaffold(
            body: Align(
              alignment: Alignment.topLeft,
              child: SizedBox(width: 360, child: PostActionsRow(post: _post)),
            ),
          ),
        ),
      ),
    );

    final shareRect = tester.getRect(find.byIcon(Icons.share));
    final saveRect = tester.getRect(find.byIcon(LucideIcons.bookmark));
    final rowRect = tester.getRect(find.byType(PostActionsRow));

    expect(saveRect.left, greaterThan(shareRect.right));
    expect(saveRect.right, rowRect.right);
    expect(find.byIcon(LucideIcons.bookmark), findsOneWidget);
  });

  testWidgets('share opens the message bottom sheet', (tester) async {
    final postProvider = PostProvider();
    addTearDown(postProvider.dispose);

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: postProvider),
          ChangeNotifierProvider(create: (_) => SaveProvider()),
        ],
        child: const MaterialApp(
          home: Scaffold(body: PostActionsRow(post: _post)),
        ),
      ),
    );

    await tester.tap(find.byIcon(Icons.share));
    await tester.pumpAndSettle();

    expect(find.text('Share post'), findsOneWidget);
    expect(find.text('Write something about this post...'), findsOneWidget);
    expect(find.text('0/280'), findsOneWidget);
    expect(find.text('Next'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'A post worth sharing');
    await tester.pump();
    expect(find.text('20/280'), findsOneWidget);

    await tester.tap(find.byTooltip('Close share post'));
    await tester.pumpAndSettle();
    expect(find.text('Share post'), findsNothing);
  });

  testWidgets('Next submits the share and updates its count', (tester) async {
    final shareService = _RecordingShareService();
    final postProvider = PostProvider(shareService: shareService)
      ..posts = List<Post>.of(const [_post]);
    addTearDown(postProvider.dispose);

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: postProvider),
          ChangeNotifierProvider(create: (_) => SaveProvider()),
        ],
        child: const MaterialApp(
          home: Scaffold(body: PostActionsRow(post: _post)),
        ),
      ),
    );

    await tester.tap(find.byIcon(Icons.share));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '  Share this  ');
    await tester.tap(find.widgetWithText(FilledButton, 'Next'));
    await tester.pumpAndSettle();

    expect(shareService.postId, 1);
    expect(shareService.caption, 'Share this');
    expect(postProvider.posts.single.shareCount, 1);
    expect(postProvider.shares.single.caption, 'Share this');
    expect(find.text('Share post'), findsNothing);
  });
}

const _post = Post(
  id: 1,
  userId: 2,
  userName: 'user',
  firstName: '',
  lastName: '',
  profileImage: '',
  content: '',
  likeCount: 0,
  commentCount: 0,
  isLiked: false,
  images: [],
);

class _RecordingShareService extends ShareService {
  int? postId;
  String? caption;

  @override
  Future<PostShare> createShare(int postId, ShareCreateRequest request) async {
    this.postId = postId;
    caption = request.toJson()['caption'] as String;

    return PostShare(
      id: 5,
      postId: postId,
      userId: 92,
      userName: '',
      caption: caption!,
      createdAt: DateTime.utc(2026, 7, 30),
      post: _post.copyWith(shareCount: 1),
    );
  }
}
