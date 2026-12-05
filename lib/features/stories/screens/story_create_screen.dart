import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:flutter_basic/features/auth/provider/auth_provider.dart';
import 'package:flutter_basic/features/stories/models/story_create_request.dart';
import 'package:flutter_basic/features/stories/providers/story_provider.dart';
import 'package:flutter_basic/core/services/image_upload_service.dart';
import 'package:flutter_basic/core/widgets/logged_in_user_avatar.dart';
import 'package:flutter_basic/features/posts/widgets/create/selected_video_preview.dart';

class CreateStoryScreen extends StatefulWidget {
  const CreateStoryScreen();
  @override
  State<CreateStoryScreen> createState() => _CreateStoryScreenState();
}

class _CreateStoryScreenState extends State<CreateStoryScreen> {
  final TextEditingController captionController = TextEditingController();
  final ImagePicker imagePicker = ImagePicker();
  final ImageUploadService uploadService = ImageUploadService();
  XFile? selectedImage;
  XFile? selectedVideo;
  bool isLoading = false;

  Future<void> pickImage() async {
    final image = await imagePicker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
    );
    if (image == null) {
      return;
    }
    setState(() {
      selectedImage = image;
      selectedVideo = null;
    });
  }

  Future<void> pickVideo() async {
    final video = await imagePicker.pickVideo(
      source: ImageSource.gallery,
      maxDuration: const Duration(seconds: 30),
    );
    if (video == null) return;

    setState(() {
      selectedVideo = video;
      selectedImage = null;
    });
  }

  void removeSelectedVideo() {
    setState(() => selectedVideo = null);
  }

  Future<void> createStory() async {
    if (selectedImage == null && selectedVideo == null) {
      showMessage('Please choose a photo or video');
      return;
    }
    setState(() {
      isLoading = true;
    });
    try {
      late final String mediaUrl;
      late final String mediaType;

      if (selectedVideo != null) {
        mediaUrl = await uploadService.uploadVideo(
          fileName: selectedVideo!.name,
          filePath: selectedVideo!.path,
        );
        mediaType = 'video';
      } else {
        mediaUrl = await uploadService.uploadImage(
          fileName: selectedImage!.name,
          filePath: selectedImage!.path,
        );
        mediaType = 'image';
      }

      final caption = captionController.text.trim();
      final request = StoryCreateRequest(
        mediaUrl: mediaUrl,
        mediaType: mediaType,
        caption: caption.isEmpty ? null : caption,
      );
      if (!mounted) return;
      await context.read<StoryProvider>().createStory(request);
      if (!mounted) return;
      Navigator.pop(context, true);
    } catch (error) {
      showMessage('Failed to create story');
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  void showMessage(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  void dispose() {
    captionController.dispose();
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
          onPressed: isLoading
              ? null
              : () {
                  Navigator.pop(context);
                },
          icon: const Icon(Icons.close, color: Colors.black),
        ),
        title: const Text(
          'Create Story',
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: ElevatedButton(
              onPressed: isLoading ? null : createStory,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                foregroundColor: Colors.white,
                minimumSize: const Size(70, 38),
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
              child: isLoading
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2.2,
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
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const LoggedInUserAvatar(radius: 22),
                const SizedBox(width: 10),
                Text(
                  authProvider.displayName,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            if (selectedVideo != null)
              SelectedVideoPreview(
                video: selectedVideo!,
                height: 300,
                onRemove: isLoading ? null : removeSelectedVideo,
              )
            else
              Container(
                height: 300,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.grey.shade200,
                  borderRadius: BorderRadius.circular(16),
                ),
                clipBehavior: Clip.antiAlias,
                child: selectedImage == null
                    ? const Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.perm_media_outlined,
                            size: 50,
                            color: Colors.blue,
                          ),
                          SizedBox(height: 10),
                          Text(
                            'Choose a photo or video',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ],
                      )
                    : Image.file(File(selectedImage!.path), fit: BoxFit.cover),
              ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: isLoading ? null : pickImage,
                    icon: const Icon(Icons.image_outlined, color: Colors.blue),
                    label: Text(
                      selectedImage == null ? 'Photo' : 'Change photo',
                      style: const TextStyle(color: Colors.blue),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: isLoading ? null : pickVideo,
                    icon: const Icon(
                      Icons.videocam_outlined,
                      color: Colors.blue,
                    ),
                    label: Text(
                      selectedVideo == null ? 'Video' : 'Change video',
                      style: const TextStyle(color: Colors.blue),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            TextField(
              controller: captionController,
              enabled: !isLoading,
              maxLines: 3,
              decoration: InputDecoration(
                hintText: 'Write a caption...',
                filled: true,
                fillColor: Colors.grey.shade100,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
