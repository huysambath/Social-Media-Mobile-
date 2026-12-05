import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_basic/app/routes/app_routes.dart';
import 'package:flutter_basic/core/constants/api_constants.dart';
import 'package:flutter_basic/features/auth/provider/auth_provider.dart';
import 'package:flutter_basic/features/stories/models/story.dart';
import 'package:flutter_basic/features/stories/providers/story_provider.dart';
import 'package:flutter_basic/features/profile/screens/edit_profile_screen.dart';
import 'package:flutter_basic/features/stories/screens/story_viewer_screen.dart';
import 'package:flutter_basic/core/services/image_upload_service.dart';
import 'package:flutter_basic/core/widgets/logged_in_user_avatar.dart';
import 'package:flutter_basic/features/stories/widgets/story_styles.dart';
import 'package:image_picker/image_picker.dart';
import 'package:lottie/lottie.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

class ProfileHeader extends StatefulWidget {
  const ProfileHeader();

  @override
  State<ProfileHeader> createState() => _ProfileHeaderState();
}

class _ProfileHeaderState extends State<ProfileHeader> {
  final imagePicker = ImagePicker();
  final imageUploadService = ImageUploadService();
  XFile? pendingCoverPhoto;
  bool isUpdatingCover = false;

  Future<void> chooseCoverPhoto() async {
    final image = await imagePicker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
      maxWidth: 1600,
    );
    if (image == null || !mounted) return;

    setState(() => pendingCoverPhoto = image);
  }

  Future<void> saveCoverPhoto() async {
    final image = pendingCoverPhoto;
    if (image == null || isUpdatingCover) return;

    setState(() => isUpdatingCover = true);

    try {
      final imageUrl = await imageUploadService.uploadImage(
        fileName: image.name,
        filePath: image.path,
      );
      if (!mounted) return;

      final auth = context.read<AuthProvider>();
      final success = await auth.updateCover(imageUrl);
      if (!mounted) return;

      if (success) {
        setState(() => pendingCoverPhoto = null);
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: success ? const Color(0xFF16A34A) : null,
          content: Text(
            success
                ? 'Cover photo updated'
                : auth.errorMessage ?? 'Could not update cover photo',
            style: success ? const TextStyle(color: Colors.white) : null,
          ),
        ),
      );
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            behavior: SnackBarBehavior.floating,
            content: Text('Could not update cover photo'),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => isUpdatingCover = false);
    }
  }

  void cancelCoverPhoto() {
    if (isUpdatingCover) return;
    setState(() => pendingCoverPhoto = null);
  }

  Widget buildCoverImage(AuthProvider auth) {
    final pendingPhoto = pendingCoverPhoto;
    if (pendingPhoto != null) {
      return Image.file(File(pendingPhoto.path), fit: BoxFit.cover);
    }

    if (!auth.hasCoverImage) {
      return Image.asset('assets/images/water.png', fit: BoxFit.cover);
    }

    return Image.network(
      ApiConstants.mediaUrl(auth.coverUrl!),
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) {
        return Image.asset('assets/images/water.png', fit: BoxFit.cover);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final stories = <Story>[];
    final allStories = context.watch<StoryProvider>().stories;

    for (final story in allStories) {
      if (story.userId == auth.userId) stories.add(story);
    }
    final hasStory = stories.isNotEmpty;

    void openProfileStory() {
      if (!hasStory) {
        Navigator.of(context).pushNamed<bool>(AppRoutes.createStory);
        return;
      }

      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => StoryViewerScreen(
            stories: stories,
            initialStoryId: stories.first.id,
          ),
        ),
      );
    }

    return Column(
      children: [
        SizedBox(
          height: 220,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(18),
                child: SizedBox(
                  height: 180,
                  width: double.infinity,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      buildCoverImage(auth),
                      Lottie.asset(
                        'assets/animations/glowing_fish_loader.json',
                        fit: BoxFit.fill,
                        repeat: true,
                      ),
                    ],
                  ),
                ),
              ),
              // Sits over the cover photo, like the Facebook profile.
              const Positioned(left: 12, top: 12, child: _ProfileMenuButton()),
              Positioned(
                right: 12,
                top: 132,
                child: _CoverCameraButton(
                  onPressed: isUpdatingCover ? null : chooseCoverPhoto,
                ),
              ),
              if (pendingCoverPhoto != null)
                Positioned(
                  right: 56,
                  top: 134,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _CoverCancelButton(
                        onPressed: isUpdatingCover ? null : cancelCoverPhoto,
                      ),
                      const SizedBox(width: 6),
                      _CoverSaveButton(
                        isLoading: isUpdatingCover,
                        onPressed: isUpdatingCover ? null : saveCoverPhoto,
                      ),
                    ],
                  ),
                ),
              Positioned(
                left: 10,
                top: 120,
                child: SizedBox(
                  width: 100,
                  height: 100,
                  child: Stack(
                    children: [
                      Semantics(
                        button: true,
                        label: hasStory
                            ? 'View your story'
                            : 'Create your story',
                        child: GestureDetector(
                          onTap: openProfileStory,
                          child: Container(
                            padding: const EdgeInsets.all(4),
                            decoration: const BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                            ),
                            child: Container(
                              padding: const EdgeInsets.all(3),
                              decoration: BoxDecoration(
                                color: hasStory
                                    ? null
                                    : const Color(0xFFE5E7EB),
                                gradient: hasStory ? storyRingGradient : null,
                                shape: BoxShape.circle,
                              ),
                              child: const LoggedInUserAvatar(radius: 43),
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        right: 2,
                        bottom: 2,
                        child: GestureDetector(
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => const EditProfileScreen(),
                              ),
                            );
                          },
                          child: Container(
                            width: 28,
                            height: 28,
                            decoration: BoxDecoration(
                              color: const Color.fromARGB(255, 53, 157, 255),
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white, width: 2),
                            ),
                            child: const Icon(
                              Icons.edit,
                              color: Colors.white,
                              size: 14,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        const _ProfileNameAndActions(),
      ],
    );
  }
}

class _CoverCameraButton extends StatelessWidget {
  const _CoverCameraButton({required this.onPressed});

  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xF2FFFFFF),
      shape: const CircleBorder(),
      elevation: 3,
      shadowColor: const Color(0x550F172A),
      child: Semantics(
        button: true,
        label: 'Change cover photo',
        child: InkWell(
          onTap: onPressed,
          customBorder: const CircleBorder(),
          child: const SizedBox(
            width: 36,
            height: 36,
            child: Icon(LucideIcons.camera, color: Color(0xFF334155), size: 19),
          ),
        ),
      ),
    );
  }
}

class _CoverSaveButton extends StatelessWidget {
  const _CoverSaveButton({required this.isLoading, required this.onPressed});

  final bool isLoading;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 32,
      child: FilledButton(
        onPressed: onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: const Color(0xFF2196F3),
          foregroundColor: Colors.white,
          disabledBackgroundColor: const Color(0xFF93C5FD),
          padding: const EdgeInsets.symmetric(horizontal: 14),
          minimumSize: const Size(64, 32),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
        ),
        child: isLoading
            ? const SizedBox.square(
                dimension: 16,
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2,
                ),
              )
            : const Text('Save'),
      ),
    );
  }
}

class _CoverCancelButton extends StatelessWidget {
  const _CoverCancelButton({required this.onPressed});

  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 32,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          backgroundColor: Colors.white,
          foregroundColor: const Color(0xFF334155),
          side: const BorderSide(color: Color(0xFFCBD5E1)),
          padding: const EdgeInsets.symmetric(horizontal: 12),
          minimumSize: const Size(68, 32),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
        ),
        child: const Text('Cancel'),
      ),
    );
  }
}

class _ProfileNameAndActions extends StatelessWidget {
  const _ProfileNameAndActions();

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final username = auth.userName?.trim() ?? '';

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                auth.displayName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Color(0xFF111827),
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                username.isEmpty ? '@user' : '@$username',
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF6B7280),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        _RoundActionButton(icon: LucideIcons.messageCircle, onPressed: () {}),
        const SizedBox(width: 10),
      ],
    );
  }
}

/// Opens the menu drawer that holds the shortcuts and the settings.
class _ProfileMenuButton extends StatelessWidget {
  const _ProfileMenuButton();

  @override
  Widget build(BuildContext context) {
    // No background: the icon sits straight on the cover photo, so it
    // carries a soft shadow to stay readable over a light image.
    return SizedBox(
      width: 42,
      height: 42,
      child: IconButton(
        tooltip: 'Open menu',
        padding: EdgeInsets.zero,
        onPressed: Scaffold.of(context).openDrawer,
        icon: const Icon(
          LucideIcons.menu,
          color: Colors.white,
          size: 26,
          shadows: [
            Shadow(color: Color(0x99000000), blurRadius: 8),
            Shadow(color: Color(0x4D000000), blurRadius: 16),
          ],
        ),
      ),
    );
  }
}

class _RoundActionButton extends StatelessWidget {
  const _RoundActionButton({required this.icon, required this.onPressed});

  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 42,
      height: 42,
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        border: Border.all(color: const Color(0xFFE5E7EB)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: IconButton(
        onPressed: onPressed,
        icon: Icon(icon, color: const Color(0xFF111827), size: 22),
      ),
    );
  }
}
