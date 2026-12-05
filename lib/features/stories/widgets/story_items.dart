import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'package:flutter_basic/core/widgets/logged_in_user_avatar.dart';
import 'package:flutter_basic/features/stories/widgets/story_styles.dart';

class YourStoryItem extends StatelessWidget {
  const YourStoryItem({
    required this.hasStory,
    this.isViewed = false,
    required this.onTap,
    required this.onAddTap,
  });

  final bool hasStory;

  /// Whether every one of your own stories has already been opened.
  final bool isViewed;
  final VoidCallback onTap;
  final VoidCallback onAddTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: hasStory ? 'View your story' : 'Create your story',
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Column(
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  width: 78,
                  height: 78,
                  padding: EdgeInsets.all(hasStory ? 3 : 1.5),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: hasStory && isViewed ? viewedStoryRingColor : null,
                    gradient: hasStory && !isViewed ? storyRingGradient : null,
                  ),
                  child: Container(
                    padding: const EdgeInsets.all(1),
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white,
                    ),
                    child: const LoggedInUserAvatar(radius: 35),
                  ),
                ),
                Positioned(
                  bottom: 0,
                  right: -2,
                  child: Semantics(
                    button: true,
                    label: 'Add a story',
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: onAddTap,
                      child: Container(
                        width: 24,
                        height: 24,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.blue,
                          border: Border.all(color: Colors.white, width: 2),
                        ),
                        child: const Icon(
                          LucideIcons.plus,
                          size: 16,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            const Text(
              'Your Story',
              style: TextStyle(color: Colors.black, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}

class StoryItem extends StatelessWidget {
  const StoryItem({
    required this.profileImage,
    required this.name,
    required this.initials,
    this.isViewed = false,
    required this.onTap,
  });

  final String profileImage;
  final String name;
  final String initials;
  final bool isViewed;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'View $name story',
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.only(left: 10),
          child: Column(
            children: [
              Container(
                width: 78,
                height: 78,
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isViewed ? viewedStoryRingColor : null,
                  gradient: isViewed ? null : storyRingGradient,
                ),
                child: Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.black,
                    border: Border.all(
                      color: const Color(0xFFFFFFFF),
                      width: 1,
                    ),
                  ),
                  child: ClipOval(
                    child: UserProfileAvatar(
                      radius: 35,
                      profileImage: profileImage,
                      initials: initials,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                name,
                style: const TextStyle(color: Colors.black, fontSize: 12),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
