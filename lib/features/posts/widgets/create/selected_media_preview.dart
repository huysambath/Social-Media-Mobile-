import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:video_player/video_player.dart';

class SelectedMediaPreview extends StatelessWidget {
  const SelectedMediaPreview({
    required this.images,
    required this.videos,
    required this.onRemoveImage,
    required this.onRemoveVideo,
  });

  final List<XFile> images;
  final List<XFile> videos;
  final ValueChanged<int>? onRemoveImage;
  final ValueChanged<int>? onRemoveVideo;

  @override
  Widget build(BuildContext context) {
    final itemCount = images.length + videos.length;
    if (itemCount == 0) {
      return const SizedBox.shrink();
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final spacing = itemCount == 1 ? 0.0 : 8.0;
        final columns = itemCount == 1 ? 1 : 2;
        final tileWidth =
            (constraints.maxWidth - spacing * (columns - 1)) / columns;
        final tileHeight = itemCount == 1 ? 220.0 : tileWidth;

        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: [
            for (var index = 0; index < images.length; index++)
              _ImageTile(
                image: images[index],
                width: tileWidth,
                height: tileHeight,
                onRemove: onRemoveImage == null
                    ? null
                    : () => onRemoveImage!(index),
              ),
            for (var index = 0; index < videos.length; index++)
              _VideoTile(
                key: ValueKey(videos[index].path),
                video: videos[index],
                width: tileWidth,
                height: tileHeight,
                onRemove: onRemoveVideo == null
                    ? null
                    : () => onRemoveVideo!(index),
              ),
          ],
        );
      },
    );
  }
}

class _ImageTile extends StatelessWidget {
  const _ImageTile({
    required this.image,
    required this.width,
    required this.height,
    required this.onRemove,
  });

  final XFile image;
  final double width;
  final double height;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    return _MediaFrame(
      width: width,
      height: height,
      onRemove: onRemove,
      child: Image.file(
        File(image.path),
        width: width,
        height: height,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) {
          return const _MediaFallback(icon: LucideIcons.imageOff);
        },
      ),
    );
  }
}

class _VideoTile extends StatefulWidget {
  const _VideoTile({
    super.key,
    required this.video,
    required this.width,
    required this.height,
    required this.onRemove,
  });

  final XFile video;
  final double width;
  final double height;
  final VoidCallback? onRemove;

  @override
  State<_VideoTile> createState() => _VideoTileState();
}

class _VideoTileState extends State<_VideoTile> {
  late VideoPlayerController _controller;
  late Future<void> _initializeFuture;

  @override
  void initState() {
    super.initState();
    _initializeController();
  }

  @override
  void didUpdateWidget(_VideoTile oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.video.path != widget.video.path) {
      _controller.dispose();
      _initializeController();
    }
  }

  void _initializeController() {
    _controller = VideoPlayerController.file(File(widget.video.path));
    _initializeFuture = _controller.initialize().then((_) {
      if (mounted) {
        setState(() {});
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _MediaFrame(
      width: widget.width,
      height: widget.height,
      onRemove: widget.onRemove,
      child: ColoredBox(
        color: Colors.black,
        child: Stack(
          fit: StackFit.expand,
          children: [
            FutureBuilder<void>(
              future: _initializeFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState != ConnectionState.done) {
                  return const Center(
                    child: SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    ),
                  );
                }

                if (snapshot.hasError || !_controller.value.isInitialized) {
                  return const _MediaFallback(icon: LucideIcons.videoOff);
                }

                return Center(
                  child: AspectRatio(
                    aspectRatio: _controller.value.aspectRatio > 0
                        ? _controller.value.aspectRatio
                        : 16 / 9,
                    child: VideoPlayer(_controller),
                  ),
                );
              },
            ),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.transparent, Color(0x66000000)],
                ),
              ),
            ),
            Center(
              child: Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: Colors.black45,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 2),
                ),
                child: const Icon(
                  LucideIcons.play,
                  color: Colors.white,
                  size: 24,
                ),
              ),
            ),
            const Positioned(left: 10, bottom: 9, child: _VideoLabel()),
          ],
        ),
      ),
    );
  }
}

class _MediaFrame extends StatelessWidget {
  const _MediaFrame({
    required this.width,
    required this.height,
    required this.child,
    required this.onRemove,
  });

  final double width;
  final double height;
  final Widget child;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: height,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: Stack(
          fit: StackFit.expand,
          children: [
            child,
            Positioned(
              top: 6,
              right: 6,
              child: _RemoveButton(onPressed: onRemove),
            ),
          ],
        ),
      ),
    );
  }
}

class _RemoveButton extends StatelessWidget {
  const _RemoveButton({required this.onPressed});

  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 32,
      height: 32,
      child: DecoratedBox(
        decoration: const BoxDecoration(
          color: Colors.black54,
          shape: BoxShape.circle,
        ),
        child: IconButton(
          padding: EdgeInsets.zero,
          onPressed: onPressed,
          icon: const Icon(LucideIcons.x, size: 18, color: Colors.white),
        ),
      ),
    );
  }
}

class _VideoLabel extends StatelessWidget {
  const _VideoLabel();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.black54,
        borderRadius: BorderRadius.circular(999),
      ),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(LucideIcons.video, color: Colors.white, size: 14),
          SizedBox(width: 4),
          Text(
            'Video',
            style: TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _MediaFallback extends StatelessWidget {
  const _MediaFallback({required this.icon});

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: const Color(0xFF111827),
      child: Center(child: Icon(icon, color: Colors.white70, size: 34)),
    );
  }
}
