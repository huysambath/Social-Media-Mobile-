import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:video_player/video_player.dart';

import 'package:flutter_basic/core/constants/api_constants.dart';

class PostVideoPlayer extends StatefulWidget {
  const PostVideoPlayer({
    required this.mediaUrl,
    this.autoPlay = false,
    this.showControls = true,
    this.fit = BoxFit.contain,
    this.looping = true,
    this.onDurationReady,
    this.showPausedOverlay = true,
  });

  final String mediaUrl;
  final bool autoPlay;
  final bool showControls;
  final BoxFit fit;
  final bool looping;
  final ValueChanged<Duration>? onDurationReady;
  final bool showPausedOverlay;

  @override
  State<PostVideoPlayer> createState() => _PostVideoPlayerState();
}

class _PostVideoPlayerState extends State<PostVideoPlayer> {
  late VideoPlayerController _controller;
  late Future<void> _initializeFuture;

  @override
  void initState() {
    super.initState();
    _createController();
  }

  @override
  void didUpdateWidget(PostVideoPlayer oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.mediaUrl != widget.mediaUrl) {
      _controller.dispose();
      _createController();
    } else if (oldWidget.looping != widget.looping &&
        _controller.value.isInitialized) {
      _controller.setLooping(widget.looping);
    } else if (!widget.autoPlay &&
        oldWidget.autoPlay &&
        _controller.value.isInitialized) {
      _controller.pause();
    } else if (widget.autoPlay &&
        !oldWidget.autoPlay &&
        _controller.value.isInitialized) {
      _controller.play();
    }
  }

  void _createController() {
    final url = ApiConstants.mediaUrl(widget.mediaUrl);
    final controller = VideoPlayerController.networkUrl(Uri.parse(url));
    _controller = controller;
    _initializeFuture = controller.initialize().then((_) async {
      if (!mounted || controller != _controller) return;

      await controller.setLooping(widget.looping);
      if (!mounted || controller != _controller) return;

      widget.onDurationReady?.call(controller.value.duration);
      if (widget.autoPlay) {
        await controller.play();
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _togglePlayback() async {
    if (_controller.value.isPlaying) {
      await _controller.pause();
    } else {
      await _controller.play();
    }
  }

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: Colors.black,
      child: FutureBuilder<void>(
        future: _initializeFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(
              child: CircularProgressIndicator(color: Colors.white),
            );
          }

          if (snapshot.hasError || _controller.value.hasError) {
            return const _VideoError();
          }

          return ValueListenableBuilder<VideoPlayerValue>(
            valueListenable: _controller,
            builder: (context, value, child) {
              return Stack(
                fit: StackFit.expand,
                children: [
                  _VideoSurface(controller: _controller, fit: widget.fit),
                  if (widget.showControls)
                    _VideoControls(
                      controller: _controller,
                      isPlaying: value.isPlaying,
                      onTogglePlayback: _togglePlayback,
                    )
                  else if (widget.showPausedOverlay && !value.isPlaying)
                    const Center(
                      child: Icon(
                        LucideIcons.circlePlay,
                        color: Colors.white,
                        size: 38,
                        shadows: [Shadow(color: Colors.black54, blurRadius: 8)],
                      ),
                    ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}

class _VideoSurface extends StatelessWidget {
  const _VideoSurface({required this.controller, required this.fit});

  final VideoPlayerController controller;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    final value = controller.value;
    if (fit == BoxFit.contain) {
      return Center(
        child: AspectRatio(
          aspectRatio: value.aspectRatio > 0 ? value.aspectRatio : 16 / 9,
          child: VideoPlayer(controller),
        ),
      );
    }

    return FittedBox(
      fit: fit,
      clipBehavior: Clip.hardEdge,
      child: SizedBox(
        width: value.size.width,
        height: value.size.height,
        child: VideoPlayer(controller),
      ),
    );
  }
}

class _VideoControls extends StatelessWidget {
  const _VideoControls({
    required this.controller,
    required this.isPlaying,
    required this.onTogglePlayback,
  });

  final VideoPlayerController controller;
  final bool isPlaying;
  final VoidCallback onTogglePlayback;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTogglePlayback,
          child: AnimatedOpacity(
            opacity: isPlaying ? 0 : 1,
            duration: const Duration(milliseconds: 180),
            child: const Center(
              child: Icon(
                LucideIcons.circlePlay,
                color: Colors.white,
                size: 68,
                shadows: [Shadow(color: Colors.black54, blurRadius: 10)],
              ),
            ),
          ),
        ),
        Positioned(
          left: 16,
          right: 16,
          bottom: 12,
          child: VideoProgressIndicator(
            controller,
            allowScrubbing: true,
            colors: const VideoProgressColors(
              playedColor: Color(0xFF2563EB),
              bufferedColor: Colors.white38,
              backgroundColor: Colors.white24,
            ),
            padding: const EdgeInsets.symmetric(vertical: 8),
          ),
        ),
      ],
    );
  }
}

class _VideoError extends StatelessWidget {
  const _VideoError();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(LucideIcons.videoOff, color: Colors.white70, size: 44),
          SizedBox(height: 10),
          Text(
            'Video could not be played',
            style: TextStyle(color: Colors.white70),
          ),
        ],
      ),
    );
  }
}
