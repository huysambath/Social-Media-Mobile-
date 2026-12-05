import 'package:flutter_basic/features/posts/providers/video_playback_provider.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('activates only the most visible post video', () {
    final provider = VideoPlaybackProvider();
    addTearDown(provider.dispose);

    provider.updateVisibility('post-1-video', 0.8);
    expect(provider.isPlaying('post-1-video'), isTrue);

    provider.updateVisibility('post-2-video', 0.9);
    expect(provider.isPlaying('post-1-video'), isFalse);
    expect(provider.isPlaying('post-2-video'), isTrue);

    provider.pauseAll();
    expect(provider.activeVideoId, isNull);

    provider.resume();
    expect(provider.isPlaying('post-2-video'), isTrue);

    provider.updateVisibility('post-1-video', 0.1);
    provider.updateVisibility('post-2-video', 0.1);
    expect(provider.activeVideoId, isNull);
  });

  test('clears the active video when changing app tabs', () {
    final provider = VideoPlaybackProvider();
    addTearDown(provider.dispose);

    provider.updateVisibility('home-post-video', 0.9);
    expect(provider.isPlaying('home-post-video'), isTrue);

    provider.clearVisibility();
    expect(provider.activeVideoId, isNull);

    provider.updateVisibility('profile-post-video', 0.9);
    expect(provider.isPlaying('home-post-video'), isFalse);
    expect(provider.isPlaying('profile-post-video'), isTrue);
  });
}
