import 'package:flutter/material.dart';
import 'package:flutter_basic/features/posts/models/post.dart';
import 'package:flutter_basic/features/posts/providers/video_playback_provider.dart';
import 'package:flutter_basic/features/posts/widgets/post_image_grid.dart';
import 'package:flutter_basic/features/posts/widgets/post_video_player.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

void main() {
  testWidgets('marks video thumbnails in a multi-media post', (tester) async {
    final playbackProvider = VideoPlaybackProvider();
    addTearDown(playbackProvider.dispose);

    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: playbackProvider,
        child: const MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 300,
              child: PostImageGrid(
                images: [
                  PostImage(
                    id: 1,
                    postId: 10,
                    mediaUrl: 'http://example.com/photo.jpg',
                    order: 0,
                  ),
                  PostImage(
                    id: 2,
                    postId: 10,
                    mediaUrl: 'http://example.com/video.mp4',
                    mediaType: 'video',
                    order: 1,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );

    final badge = find.byWidgetPredicate(
      (widget) =>
          widget is Semantics && widget.properties.label == 'Video thumbnail',
    );
    expect(badge, findsOneWidget);
    expect(find.byIcon(LucideIcons.play), findsOneWidget);
    expect(find.text('Video'), findsNothing);
    expect(tester.getSize(badge), const Size.square(46));
    expect(
      tester.getCenter(badge),
      tester.getCenter(find.byType(PostVideoPlayer)),
    );
  });
}
