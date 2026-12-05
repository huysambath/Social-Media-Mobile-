import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'package:flutter_basic/features/stories/models/story.dart';
import 'package:flutter_basic/features/stories/widgets/story_items.dart';

class StoryStrip extends StatelessWidget {
  const StoryStrip({
    required this.hasYourStory,
    this.yourStoriesAllSeen = false,
    required this.stories,
    required this.isLoading,
    required this.errorMessage,
    required this.onRetry,
    required this.onAddStory,
    required this.onYourStoryTap,
    required this.onStoryTap,
  });

  final bool hasYourStory;
  final bool yourStoriesAllSeen;
  final List<Story> stories;
  final bool isLoading;
  final String? errorMessage;
  final VoidCallback onRetry;
  final VoidCallback onAddStory;
  final VoidCallback onYourStoryTap;
  final ValueChanged<Story> onStoryTap;

  bool get _showLoading {
    return isLoading && stories.isEmpty;
  }

  bool get _showRetry {
    return errorMessage != null && stories.isEmpty;
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 15),
        child: Row(
          children: [
            YourStoryItem(
              hasStory: hasYourStory,
              isViewed: yourStoriesAllSeen,
              onTap: onYourStoryTap,
              onAddTap: onAddStory,
            ),
            for (final story in stories)
              StoryItem(
                profileImage: story.profileImage,
                name: story.displayName,
                initials: story.initials,
                isViewed: story.isViewed,
                onTap: () => onStoryTap(story),
              ),
            if (_showLoading)
              const Padding(
                padding: EdgeInsets.only(left: 24),
                child: SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              )
            else if (_showRetry)
              Padding(
                padding: const EdgeInsets.only(left: 12),
                child: IconButton(
                  tooltip: 'Retry loading stories',
                  onPressed: onRetry,
                  icon: const Icon(LucideIcons.refreshCw),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
