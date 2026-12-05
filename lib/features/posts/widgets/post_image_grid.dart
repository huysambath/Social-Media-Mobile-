import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'package:flutter_basic/core/constants/api_constants.dart';
import 'package:flutter_basic/features/posts/models/post.dart';
import 'package:flutter_basic/features/posts/providers/video_playback_provider.dart';
import 'package:flutter_basic/features/posts/widgets/post_video_player.dart';
import 'package:provider/provider.dart';

/// Displays a responsive grid of images attached to a post.
class PostImageGrid extends StatelessWidget {
  const PostImageGrid({required this.images});

  final List<PostImage> images;

  static const double _maxTileSize = 110;
  static const double _gap = 10;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (images.length == 1 && images.single.isVideo) {
          return _FeaturedVideo(image: images.single);
        }

        if (images.length < 4) {
          return _ImageRow(
            images: images,
            tileSize: _tileSize(
              maxWidth: constraints.maxWidth,
              columnCount: images.length,
            ),
          );
        }

        final tileSize = _tileSize(
          maxWidth: constraints.maxWidth,
          columnCount: 2,
        );

        return _FourImageGrid(images: images, tileSize: tileSize);
      },
    );
  }

  double _tileSize({required double maxWidth, required int columnCount}) {
    final availableWidth = maxWidth - (_gap * (columnCount - 1));
    final fittedSize = availableWidth / columnCount;
    return fittedSize < _maxTileSize ? fittedSize : _maxTileSize;
  }
}

class _FeaturedVideo extends StatefulWidget {
  const _FeaturedVideo({required this.image});

  final PostImage image;

  @override
  State<_FeaturedVideo> createState() => _FeaturedVideoState();
}

class _FeaturedVideoState extends State<_FeaturedVideo> {
  static int _nextInstanceId = 0;

  late String _videoId;

  @override
  void initState() {
    super.initState();
    _videoId = _createVideoId();
  }

  @override
  void didUpdateWidget(_FeaturedVideo oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.image.id != widget.image.id ||
        oldWidget.image.postId != widget.image.postId) {
      _videoId = _createVideoId();
    }
  }

  String _createVideoId() {
    final instanceId = _nextInstanceId++;
    return 'post-${widget.image.postId}-media-${widget.image.id}-$instanceId';
  }

  Future<void> _openPreview(BuildContext context) async {
    final playbackProvider = context.read<VideoPlaybackProvider>();
    playbackProvider.pauseAll();

    await showDialog<void>(
      context: context,
      barrierColor: Colors.black,
      builder: (_) {
        return _PostImagePreviewDialog(images: [widget.image], initialIndex: 0);
      },
    );

    playbackProvider.resume();
  }

  @override
  Widget build(BuildContext context) {
    final playbackProvider = context.watch<VideoPlaybackProvider>();

    return _VideoVisibilityReporter(
      videoId: _videoId,
      child: GestureDetector(
        onTap: () => _openPreview(context),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: AspectRatio(
            aspectRatio: 4 / 5,
            child: PostVideoPlayer(
              mediaUrl: widget.image.mediaUrl,
              autoPlay: playbackProvider.isPlaying(_videoId),
              showControls: false,
              showPausedOverlay: false,
            ),
          ),
        ),
      ),
    );
  }
}

class _VideoVisibilityReporter extends StatefulWidget {
  const _VideoVisibilityReporter({required this.videoId, required this.child});

  final String videoId;
  final Widget child;

  @override
  State<_VideoVisibilityReporter> createState() {
    return _VideoVisibilityReporterState();
  }
}

class _VideoVisibilityReporterState extends State<_VideoVisibilityReporter> {
  ScrollPosition? _scrollPosition;
  VideoPlaybackProvider? _playbackProvider;
  bool _measurementScheduled = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    _playbackProvider = context.read<VideoPlaybackProvider>();
    final position = Scrollable.maybeOf(context)?.position;
    if (_scrollPosition != position) {
      _scrollPosition?.removeListener(_scheduleMeasurement);
      _scrollPosition = position;
      _scrollPosition?.addListener(_scheduleMeasurement);
    }
    _scheduleMeasurement();
  }

  @override
  void didUpdateWidget(_VideoVisibilityReporter oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.videoId != widget.videoId) {
      _playbackProvider?.removeVideo(oldWidget.videoId);
    }
    _scheduleMeasurement();
  }

  void _scheduleMeasurement() {
    if (_measurementScheduled) return;

    _measurementScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _measurementScheduled = false;
      if (!mounted) return;
      _measureVisibility();
    });
  }

  void _measureVisibility() {
    if (!TickerMode.valuesOf(context).enabled) {
      _playbackProvider?.updateVisibility(widget.videoId, 0);
      return;
    }

    final renderObject = context.findRenderObject();
    if (renderObject is! RenderBox || !renderObject.hasSize) return;

    final top = renderObject.localToGlobal(Offset.zero).dy;
    final bottom = top + renderObject.size.height;
    final screenHeight = MediaQuery.sizeOf(context).height;
    final visibleHeight =
        (bottom.clamp(0.0, screenHeight) - top.clamp(0.0, screenHeight)).clamp(
          0.0,
          renderObject.size.height,
        );
    final visibleFraction = renderObject.size.height == 0
        ? 0.0
        : visibleHeight / renderObject.size.height;

    _playbackProvider?.updateVisibility(widget.videoId, visibleFraction);
  }

  @override
  void dispose() {
    _scrollPosition?.removeListener(_scheduleMeasurement);
    _playbackProvider?.removeVideo(widget.videoId);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

class _FourImageGrid extends StatelessWidget {
  const _FourImageGrid({required this.images, required this.tileSize});

  final List<PostImage> images;
  final double tileSize;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: tileSize * 2 + PostImageGrid._gap,
      height: tileSize * 2 + PostImageGrid._gap,
      child: Column(
        children: [
          Row(
            children: [
              _PostImageButton(images: images, index: 0, size: tileSize),
              const SizedBox(width: PostImageGrid._gap),
              _PostImageButton(images: images, index: 1, size: tileSize),
            ],
          ),
          const SizedBox(height: PostImageGrid._gap),
          Row(
            children: [
              _PostImageButton(images: images, index: 2, size: tileSize),
              const SizedBox(width: PostImageGrid._gap),
              _PostImageButton(
                images: images,
                index: 3,
                size: tileSize,
                extraCount: images.length - 4,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ImageRow extends StatelessWidget {
  const _ImageRow({required this.images, required this.tileSize});

  final List<PostImage> images;
  final double tileSize;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (var index = 0; index < images.length; index++) ...[
          if (index > 0) const SizedBox(width: PostImageGrid._gap),
          _PostImageButton(images: images, index: index, size: tileSize),
        ],
      ],
    );
  }
}

class _PostImageButton extends StatelessWidget {
  const _PostImageButton({
    required this.images,
    required this.index,
    required this.size,
    this.extraCount = 0,
  });

  final List<PostImage> images;
  final int index;
  final double size;
  final int extraCount;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () async {
        final playbackProvider = context.read<VideoPlaybackProvider>();
        playbackProvider.pauseAll();
        await showDialog<void>(
          context: context,
          barrierColor: Colors.black,
          builder: (_) {
            return _PostImagePreviewDialog(images: images, initialIndex: index);
          },
        );
        playbackProvider.resume();
      },
      child: SizedBox(
        width: size,
        height: size,
        child: _PostImageTile(image: images[index], extraCount: extraCount),
      ),
    );
  }
}

class _PostImageTile extends StatelessWidget {
  const _PostImageTile({required this.image, this.extraCount = 0});

  final PostImage image;
  final int extraCount;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (image.isVideo)
            PostVideoPlayer(
              mediaUrl: image.mediaUrl,
              showControls: false,
              showPausedOverlay: false,
              fit: BoxFit.cover,
            )
          else
            Image.network(
              ApiConstants.mediaUrl(image.mediaUrl),
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return const _MissingImageIcon();
              },
            ),
          if (extraCount > 0) _ExtraImagesOverlay(extraCount: extraCount),
          if (image.isVideo && extraCount == 0) const _VideoThumbnailBadge(),
        ],
      ),
    );
  }
}

class _VideoThumbnailBadge extends StatelessWidget {
  const _VideoThumbnailBadge();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: IgnorePointer(
        child: Semantics(
          label: 'Video thumbnail',
          child: Container(
            width: 46,
            height: 46,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.68),
              shape: BoxShape.circle,
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.45),
                width: 1.5,
              ),
            ),
            child: const Padding(
              padding: EdgeInsets.only(left: 2),
              child: Icon(LucideIcons.play, color: Colors.white, size: 24),
            ),
          ),
        ),
      ),
    );
  }
}

class _ExtraImagesOverlay extends StatelessWidget {
  const _ExtraImagesOverlay({required this.extraCount});

  final int extraCount;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.black.withValues(alpha: 0.45),
      child: Center(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(LucideIcons.plus, color: Colors.white, size: 20),
            Text(
              extraCount.toString(),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PostImagePreviewDialog extends StatefulWidget {
  const _PostImagePreviewDialog({
    required this.images,
    required this.initialIndex,
  });

  final List<PostImage> images;
  final int initialIndex;

  @override
  State<_PostImagePreviewDialog> createState() =>
      _PostImagePreviewDialogState();
}

class _PostImagePreviewDialogState extends State<_PostImagePreviewDialog> {
  late final PageController _pageController;
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    _pageController = PageController(initialPage: widget.initialIndex);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog.fullscreen(
      backgroundColor: Colors.black,
      child: ColoredBox(
        color: Colors.black,
        child: Stack(
          children: [
            Positioned.fill(
              child: _ImagePreviewPager(
                images: widget.images,
                controller: _pageController,
                currentIndex: _currentIndex,
                onPageChanged: (index) {
                  setState(() => _currentIndex = index);
                },
              ),
            ),
            const _ClosePreviewButton(),
            _ImageCounter(
              currentIndex: _currentIndex,
              imageCount: widget.images.length,
            ),
          ],
        ),
      ),
    );
  }
}

class _ImagePreviewPager extends StatelessWidget {
  const _ImagePreviewPager({
    required this.images,
    required this.controller,
    required this.currentIndex,
    required this.onPageChanged,
  });

  final List<PostImage> images;
  final PageController controller;
  final int currentIndex;
  final ValueChanged<int> onPageChanged;

  @override
  Widget build(BuildContext context) {
    return PageView.builder(
      controller: controller,
      itemCount: images.length,
      onPageChanged: onPageChanged,
      itemBuilder: (context, index) {
        final media = images[index];

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 72),
          child: Center(
            child: media.isVideo
                ? SizedBox.expand(
                    child: PostVideoPlayer(
                      mediaUrl: media.mediaUrl,
                      autoPlay: index == currentIndex,
                    ),
                  )
                : InteractiveViewer(
                    minScale: 1,
                    maxScale: 4,
                    child: Image.network(
                      ApiConstants.mediaUrl(media.mediaUrl),
                      fit: BoxFit.contain,
                      errorBuilder: (context, error, stackTrace) {
                        return const _MissingImageIcon(
                          color: Colors.white,
                          size: 56,
                          backgroundColor: Color.fromARGB(0, 243, 18, 18),
                        );
                      },
                    ),
                  ),
          ),
        );
      },
    );
  }
}

class _ClosePreviewButton extends StatelessWidget {
  const _ClosePreviewButton();

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: 12,
      left: 12,
      child: IconButton(
        onPressed: () => Navigator.pop(context),
        style: IconButton.styleFrom(
          backgroundColor: Colors.white.withValues(alpha: 0.14),
          foregroundColor: Colors.white,
          side: BorderSide(color: Colors.white.withValues(alpha: 0.16)),
        ),
        icon: const Icon(LucideIcons.x, color: Colors.white, size: 26),
      ),
    );
  }
}

class _ImageCounter extends StatelessWidget {
  const _ImageCounter({required this.currentIndex, required this.imageCount});

  final int currentIndex;
  final int imageCount;

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: 17,
      right: 16,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.14),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: Colors.white.withValues(alpha: 0.16)),
        ),
        child: Text(
          '${currentIndex + 1}/$imageCount',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 14,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

class _MissingImageIcon extends StatelessWidget {
  const _MissingImageIcon({
    this.color = const Color.fromARGB(255, 100, 149, 255),
    this.size,
    this.backgroundColor = const Color(0xFFF3F4F6),
  });

  final Color color;
  final double? size;
  final Color backgroundColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: backgroundColor,
      alignment: Alignment.center,
      child: Icon(LucideIcons.imageOff, color: color, size: size),
    );
  }
}
