import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

import 'package:flutter_basic/features/auth/provider/auth_provider.dart';
import 'package:flutter_basic/features/posts/models/post_create_request.dart';
import 'package:flutter_basic/features/posts/providers/post_provider.dart';
import 'package:flutter_basic/core/services/image_upload_service.dart';
import 'package:flutter_basic/core/widgets/logged_in_user_avatar.dart';
import 'package:flutter_basic/features/posts/widgets/hashtag_text.dart';
import 'package:flutter_basic/features/posts/widgets/post_stickers.dart';
import 'package:flutter_basic/features/posts/widgets/create/media_action_button.dart';
import 'package:flutter_basic/features/posts/widgets/create/selected_media_preview.dart';
import 'package:flutter_basic/features/posts/widgets/create/selected_sticker_preview.dart';
import 'package:flutter_basic/features/posts/widgets/create/sticker_picker_sheet.dart';

class CreatePostScreen extends StatefulWidget {
  const CreatePostScreen();

  @override
  State<CreatePostScreen> createState() {
    return _CreatePostScreenState();
  }
}

class _CreatePostScreenState extends State<CreatePostScreen> {
  final HashtagTextEditingController postController =
      HashtagTextEditingController();
  final TextEditingController linkController = TextEditingController();

  final ImagePicker imagePicker = ImagePicker();
  final ImageUploadService imageUploadService = ImageUploadService();

  List<XFile> selectedImages = [];
  List<XFile> selectedVideos = [];
  PostSticker? selectedSticker;
  bool showLinkInput = false;

  bool isPosting = false;

  void toggleLinkInput() {
    setState(() {
      showLinkInput = !showLinkInput;
      if (!showLinkInput) linkController.clear();
    });
  }

  void removeLink() {
    setState(() {
      showLinkInput = false;
      linkController.clear();
    });
  }

  // Choose multiple photos from gallery
  Future<void> pickImages() async {
    final images = await imagePicker.pickMultiImage(imageQuality: 80);

    if (images.isEmpty) {
      return;
    }

    setState(() {
      selectedImages.addAll(images);
    });
  }

  // Remove one selected photo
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

  // Remove selected sticker
  void removeSticker() {
    setState(() {
      selectedSticker = null;
    });
  }

  // Upload all selected photos
  Future<List<String>> uploadImages() async {
    List<String> imageUrls = [];

    for (final image in selectedImages) {
      final imageUrl = await imageUploadService.uploadImage(
        fileName: image.name,
        filePath: image.path,
      );

      imageUrls.add(imageUrl);
    }

    return imageUrls;
  }

  Future<List<PostMediaRequest>> uploadMedia() async {
    final imageUrls = await uploadImages();
    final media = imageUrls
        .map(
          (mediaUrl) =>
              PostMediaRequest(mediaUrl: mediaUrl, mediaType: 'image'),
        )
        .toList();

    for (final video in selectedVideos) {
      final videoUrl = await imageUploadService.uploadVideo(
        fileName: video.name,
        filePath: video.path,
      );
      media.add(PostMediaRequest(mediaUrl: videoUrl, mediaType: 'video'));
    }

    return media;
  }

  // Combine text, link and sticker
  String getPostContent() {
    String content = postController.text.trim();

    final link = linkController.text.trim();
    if (link.isNotEmpty) {
      content = content.isEmpty ? link : '$content\n\n$link';
    }

    if (selectedSticker == null) {
      return content;
    }

    if (content.isEmpty) {
      return selectedSticker!.contentToken;
    }

    return '$content\n\n${selectedSticker!.contentToken}';
  }

  // Create the post
  Future<void> submitPost() async {
    final content = postController.text.trim();
    final link = linkController.text.trim();

    final hasText = content.isNotEmpty;
    final hasLink = link.isNotEmpty;
    final hasImages = selectedImages.isNotEmpty;
    final hasVideos = selectedVideos.isNotEmpty;
    final hasSticker = selectedSticker != null;

    if (!hasText && !hasLink && !hasImages && !hasVideos && !hasSticker) {
      showMessage(
        'Write something, add a link, choose a photo or video, or pick a sticker',
      );

      return;
    }

    setState(() {
      isPosting = true;
    });

    try {
      final media = await uploadMedia();
      final postContent = getPostContent();

      final request = PostCreateRequest(content: postContent, media: media);

      if (!mounted) {
        return;
      }

      final success = await context.read<PostProvider>().createPost(request);

      if (!success) {
        showMessage('Failed to create post');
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

      showMessage('Failed to create post');
    } finally {
      if (mounted) {
        setState(() {
          isPosting = false;
        });
      }
    }
  }

  // Show error message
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
    linkController.dispose();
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
          onPressed: isPosting
              ? null
              : () {
                  Navigator.pop(context);
                },
          icon: const Icon(LucideIcons.x, color: Colors.black),
        ),

        title: const Text(
          'Create Post',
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
              onPressed: isPosting ? null : submitPost,

              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                foregroundColor: Colors.white,
                minimumSize: const Size(70, 38),
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),

              child: isPosting
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                  : const Text(
                      'Post',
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
                        enabled: !isPosting,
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

                      // Selected media
                      if (selectedImages.isNotEmpty ||
                          selectedVideos.isNotEmpty)
                        SelectedMediaPreview(
                          images: selectedImages,
                          videos: selectedVideos,
                          onRemoveImage: isPosting ? null : removeImage,
                          onRemoveVideo: isPosting ? null : removeVideo,
                        ),

                      // Selected sticker
                      if (selectedSticker != null) ...[
                        const SizedBox(height: 12),
                        SelectedStickerPreview(
                          sticker: selectedSticker!,
                          onRemove: isPosting ? null : removeSticker,
                        ),
                      ],

                      // Link input
                      if (showLinkInput) ...[
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF3F4F6),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: Colors.black12),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                LucideIcons.link,
                                size: 18,
                                color: Color(0xFF2563EB),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: TextField(
                                  controller: linkController,
                                  enabled: !isPosting,
                                  autofocus: true,
                                  keyboardType: TextInputType.url,
                                  textInputAction: TextInputAction.done,
                                  decoration: const InputDecoration(
                                    hintText: 'Paste your link here',
                                    hintStyle: TextStyle(color: Colors.grey),
                                    border: InputBorder.none,
                                    isDense: true,
                                  ),
                                ),
                              ),
                              IconButton(
                                onPressed: isPosting ? null : removeLink,
                                icon: const Icon(
                                  LucideIcons.x,
                                  size: 18,
                                  color: Colors.grey,
                                ),
                                padding: EdgeInsets.zero,
                                constraints: const BoxConstraints(),
                              ),
                            ],
                          ),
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
                      onPressed: isPosting ? null : pickImages,
                    ),

                    const SizedBox(width: 10),

                    MediaActionButton(
                      icon: LucideIcons.video,
                      label: 'Video',
                      color: Colors.blue,
                      onPressed: isPosting ? null : pickVideos,
                    ),

                    const SizedBox(width: 10),

                    MediaActionButton(
                      icon: LucideIcons.smile,
                      label: 'Sticker',
                      color: Colors.orange,
                      onPressed: isPosting ? null : pickSticker,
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
