import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';
import 'package:video_player/video_player.dart';

import 'package:flutter_basic/core/constants/api_constants.dart';
import 'package:flutter_basic/core/services/image_upload_service.dart';
import 'package:flutter_basic/core/widgets/logged_in_user_avatar.dart';
import 'package:flutter_basic/features/auth/provider/auth_provider.dart';
import 'package:flutter_basic/features/posts/models/post.dart';
import 'package:flutter_basic/features/posts/models/post_update_request.dart';
import 'package:flutter_basic/features/posts/providers/post_provider.dart';
import 'package:flutter_basic/features/posts/widgets/create/media_action_button.dart';
import 'package:flutter_basic/features/posts/widgets/create/selected_sticker_preview.dart';
import 'package:flutter_basic/features/posts/widgets/create/sticker_picker_sheet.dart';
import 'package:flutter_basic/features/posts/widgets/post_stickers.dart';
import 'package:flutter_basic/features/posts/widgets/post_video_player.dart';

class EditPostScreen extends StatefulWidget {
  const EditPostScreen({required this.post});

  final Post post;

  @override
  State<EditPostScreen> createState() {
    return _EditPostScreenState();
  }
}

class _EditPostScreenState extends State<EditPostScreen> {
  late final TextEditingController postController = TextEditingController(
    text: removePostStickerToken(widget.post.content),
  );

  final ImagePicker imagePicker = ImagePicker();
  final ImageUploadService imageUploadService = ImageUploadService();

  late List<PostImage> keptExistingMedia = List<PostImage>.of(
    widget.post.images,
  );
  List<XFile> selectedImages = [];
  List<XFile> selectedVideos = [];
  late PostSticker? selectedSticker = extractPostSticker(widget.post.content);

  bool isSaving = false;

  void removeExistingMedia(int index) {
    setState(() {
      keptExistingMedia.removeAt(index);
    });
  }

  Future<void> pickImages() async {
    final images = await imagePicker.pickMultiImage(imageQuality: 80);
    if (images.isEmpty) {
      return;
    }

    setState(() {
      selectedImages.addAll(images);
    });
  }

  void removeImage(int index) {
    setState(() {
      selectedImages.removeAt(index);
    });
  }

  Future<void> pickVideos() async {
    final videos = await imagePicker.pickMultiVideo();
    if (videos.isEmpty || !mounted) {
      return;
    }

    const maxVideoBytes = 100 * 1024 * 1024;
    final validVideos = <XFile>[];
    var oversizedCount = 0;

    for (final video in videos) {
      if (await video.length() > maxVideoBytes) {
        oversizedCount++;
      } else {
        validVideos.add(video);
      }
    }

    if (!mounted) {
      return;
    }

    if (oversizedCount > 0) {
      showMessage(
        oversizedCount == 1
            ? '1 video was skipped because it is larger than 100 MB'
            : '$oversizedCount videos were skipped because they are larger than 100 MB',
      );
    }

    if (validVideos.isEmpty) {
      return;
    }

    setState(() {
      selectedVideos.addAll(validVideos);
    });
  }

  void removeVideo(int index) {
    setState(() {
      selectedVideos.removeAt(index);
    });
  }

  // Open sticker bottom sheet
  Future<void> pickSticker() async {
    final sticker = await showModalBottomSheet<PostSticker>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return const StickerPickerSheet(stickers: postStickers);
      },
    );

    if (sticker == null) {
      return;
    }

    setState(() {
      selectedSticker = sticker;
    });
  }

  void removeSticker() {
    setState(() {
      selectedSticker = null;
    });
  }

  // Combine text and sticker
  String getPostContent() {
    final content = postController.text.trim();

    if (selectedSticker == null) {
      return content;
    }

    if (content.isEmpty) {
      return selectedSticker!.contentToken;
    }

    return '$content\n\n${selectedSticker!.contentToken}';
  }

  // Uploads newly added photos/videos and appends them after the kept media.
  Future<List<PostUpdateMediaRequest>> buildMediaList() async {
    final media = <PostUpdateMediaRequest>[];
    var order = 0;

    for (final existing in keptExistingMedia) {
      media.add(
        PostUpdateMediaRequest(
          mediaUrl: existing.mediaUrl,
          mediaType: existing.mediaType,
          order: order++,
        ),
      );
    }

    for (final image in selectedImages) {
      final imageUrl = await imageUploadService.uploadImage(
        fileName: image.name,
        filePath: image.path,
      );
      media.add(
        PostUpdateMediaRequest(
          mediaUrl: imageUrl,
          mediaType: 'image',
          order: order++,
        ),
      );
    }

    for (final video in selectedVideos) {
      final videoUrl = await imageUploadService.uploadVideo(
        fileName: video.name,
        filePath: video.path,
      );
      media.add(
        PostUpdateMediaRequest(
          mediaUrl: videoUrl,
          mediaType: 'video',
          order: order++,
        ),
      );
    }

    return media;
  }

  Future<void> submitUpdate() async {
    final postContent = getPostContent();

    final hasText = postContent.isNotEmpty;
    final hasExistingMedia = keptExistingMedia.isNotEmpty;
    final hasImages = selectedImages.isNotEmpty;
    final hasVideos = selectedVideos.isNotEmpty;

    if (!hasText && !hasExistingMedia && !hasImages && !hasVideos) {
      showMessage('Write something, keep a photo or video, or pick a sticker');
      return;
    }

    setState(() {
      isSaving = true;
    });

    try {
      final media = await buildMediaList();

      if (!mounted) {
        return;
      }

      final success = await context.read<PostProvider>().updatePost(
        widget.post.id,
        PostUpdateRequest(content: postContent, media: media),
      );

      if (!success) {
        showMessage('Failed to update post');
        return;
      }

      if (!mounted) {
        return;
      }

      Navigator.pop(context, true);
    } catch (error) {
      if (!mounted) {
        return;
      }

      showMessage('Failed to update post');
    } finally {
      if (mounted) {
        setState(() {
          isSaving = false;
        });
      }
    }
  }

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.redAccent,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  void dispose() {
    postController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();

    return Scaffold(
      backgroundColor: Colors.white,

      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,

        leading: IconButton(
          onPressed: isSaving ? null : () => Navigator.pop(context),
          icon: const Icon(LucideIcons.x, color: Colors.black),
        ),

        title: const Text(
          'Edit Post',
          style: TextStyle(
            color: Colors.black,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),

        centerTitle: true,

        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: ElevatedButton(
              onPressed: isSaving ? null : submitUpdate,

              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                foregroundColor: Colors.white,
                minimumSize: const Size(70, 38),
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),

              child: isSaving
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                  : const Text(
                      'Save',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
            ),
          ),
        ],
      ),

      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),

          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // User information
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        child: Row(
                          children: [
                            const LoggedInUserAvatar(radius: 22),
                            const SizedBox(width: 10),
                            Text(
                              authProvider.displayName,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Post text field
                      TextFormField(
                        controller: postController,
                        enabled: !isSaving,
                        maxLines: null,
                        minLines: 4,
                        keyboardType: TextInputType.multiline,
                        decoration: const InputDecoration(
                          hintText: "What's on your mind?",
                          hintStyle: TextStyle(
                            color: Colors.grey,
                            fontSize: 16,
                          ),
                          border: InputBorder.none,
                        ),
                      ),

                      // All photos/videos (kept + newly added) in one grid
                      if (keptExistingMedia.isNotEmpty ||
                          selectedImages.isNotEmpty ||
                          selectedVideos.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        _MediaPreviewGrid(
                          existingMedia: keptExistingMedia,
                          newImages: selectedImages,
                          newVideos: selectedVideos,
                          onRemoveExisting: isSaving
                              ? null
                              : removeExistingMedia,
                          onRemoveImage: isSaving ? null : removeImage,
                          onRemoveVideo: isSaving ? null : removeVideo,
                        ),
                      ],

                      // Selected sticker
                      if (selectedSticker != null) ...[
                        const SizedBox(height: 12),
                        SelectedStickerPreview(
                          sticker: selectedSticker!,
                          onRemove: isSaving ? null : removeSticker,
                        ),
                      ],
                      const SizedBox(height: 16),
                    ],
                  ),
                ),
              ),

              // Bottom media buttons
              Container(
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: const BoxDecoration(
                  border: Border(top: BorderSide(color: Colors.black12)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    MediaActionButton(
                      icon: LucideIcons.image,
                      label: 'Photo',
                      color: Colors.green,
                      onPressed: isSaving ? null : pickImages,
                    ),

                    const SizedBox(width: 10),

                    MediaActionButton(
                      icon: LucideIcons.video,
                      label: 'Video',
                      color: Colors.blue,
                      onPressed: isSaving ? null : pickVideos,
                    ),

                    const SizedBox(width: 10),

                    MediaActionButton(
                      icon: LucideIcons.smile,
                      label: 'Sticker',
                      color: Colors.orange,
                      onPressed: isSaving ? null : pickSticker,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Renders kept existing media and newly added media as one uniformly
// shaped grid, so a photo doesn't change shape depending on where it came
// from.
class _MediaPreviewGrid extends StatelessWidget {
  const _MediaPreviewGrid({
    required this.existingMedia,
    required this.newImages,
    required this.newVideos,
    required this.onRemoveExisting,
    required this.onRemoveImage,
    required this.onRemoveVideo,
  });

  final List<PostImage> existingMedia;
  final List<XFile> newImages;
  final List<XFile> newVideos;
  final ValueChanged<int>? onRemoveExisting;
  final ValueChanged<int>? onRemoveImage;
  final ValueChanged<int>? onRemoveVideo;

  @override
  Widget build(BuildContext context) {
    final itemCount =
        existingMedia.length + newImages.length + newVideos.length;
    if (itemCount == 0) return const SizedBox.shrink();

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
            for (var index = 0; index < existingMedia.length; index++)
              _MediaTile(
                key: ValueKey(
                  'existing-${existingMedia[index].id}-${existingMedia[index].mediaUrl}',
                ),
                width: tileWidth,
                height: tileHeight,
                onRemove: onRemoveExisting == null
                    ? null
                    : () => onRemoveExisting!(index),
                child: _ExistingMediaContent(media: existingMedia[index]),
              ),
            for (var index = 0; index < newImages.length; index++)
              _MediaTile(
                key: ValueKey('new-image-${newImages[index].path}'),
                width: tileWidth,
                height: tileHeight,
                onRemove: onRemoveImage == null
                    ? null
                    : () => onRemoveImage!(index),
                child: _LocalImageContent(image: newImages[index]),
              ),
            for (var index = 0; index < newVideos.length; index++)
              _MediaTile(
                key: ValueKey('new-video-${newVideos[index].path}'),
                width: tileWidth,
                height: tileHeight,
                onRemove: onRemoveVideo == null
                    ? null
                    : () => onRemoveVideo!(index),
                child: _LocalVideoContent(video: newVideos[index]),
              ),
          ],
        );
      },
    );
  }
}

class _MediaTile extends StatelessWidget {
  const _MediaTile({
    super.key,
    required this.width,
    required this.height,
    required this.onRemove,
    required this.child,
  });

  final double width;
  final double height;
  final VoidCallback? onRemove;
  final Widget child;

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
              child: SizedBox(
                width: 32,
                height: 32,
                child: DecoratedBox(
                  decoration: const BoxDecoration(
                    color: Colors.black54,
                    shape: BoxShape.circle,
                  ),
                  child: IconButton(
                    padding: EdgeInsets.zero,
                    onPressed: onRemove,
                    icon: const Icon(
                      LucideIcons.x,
                      size: 18,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ExistingMediaContent extends StatelessWidget {
  const _ExistingMediaContent({required this.media});

  final PostImage media;

  @override
  Widget build(BuildContext context) {
    if (media.isVideo) {
      return PostVideoPlayer(
        mediaUrl: media.mediaUrl,
        showControls: false,
        showPausedOverlay: true,
      );
    }

    return Image.network(
      ApiConstants.mediaUrl(media.mediaUrl),
      fit: BoxFit.cover,
      errorBuilder: (_, _, _) =>
          const _MediaFallback(icon: LucideIcons.imageOff),
    );
  }
}

class _LocalImageContent extends StatelessWidget {
  const _LocalImageContent({required this.image});

  final XFile image;

  @override
  Widget build(BuildContext context) {
    return Image.file(
      File(image.path),
      fit: BoxFit.cover,
      errorBuilder: (_, _, _) =>
          const _MediaFallback(icon: LucideIcons.imageOff),
    );
  }
}

class _LocalVideoContent extends StatefulWidget {
  const _LocalVideoContent({required this.video});

  final XFile video;

  @override
  State<_LocalVideoContent> createState() => _LocalVideoContentState();
}

class _LocalVideoContentState extends State<_LocalVideoContent> {
  late VideoPlayerController _controller;
  late Future<void> _initializeFuture;

  @override
  void initState() {
    super.initState();
    _initializeController();
  }

  void _initializeController() {
    _controller = VideoPlayerController.file(File(widget.video.path));
    _initializeFuture = _controller.initialize().then((_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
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
          const Center(
            child: Icon(
              LucideIcons.play,
              color: Colors.white,
              size: 34,
              shadows: [Shadow(color: Colors.black54, blurRadius: 8)],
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
