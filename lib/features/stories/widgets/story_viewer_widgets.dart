import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'package:flutter_basic/core/constants/api_constants.dart';
import 'package:flutter_basic/core/utils/date_time_utils.dart';
import 'package:flutter_basic/features/posts/widgets/post_menu_widgets.dart';
import 'package:flutter_basic/features/stories/models/story.dart';
import 'package:flutter_basic/core/widgets/logged_in_user_avatar.dart';
import 'package:flutter_basic/features/posts/widgets/post_video_player.dart';

class StoryViewerHeader extends StatelessWidget {
  const StoryViewerHeader({
    required this.story,
    required this.onClose,
    this.isOwnStory = false,
    this.isDeleting = false,
    this.onDelete,
  });

  final Story story;
  final VoidCallback onClose;

  /// Whether the logged-in user owns this story, so only they see delete.
  final bool isOwnStory;
  final bool isDeleting;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        UserProfileAvatar(
          radius: 18,
          profileImage: story.profileImage,
          initials: story.initials,
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Row(
            children: [
              Flexible(
                child: Text(
                  story.displayName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                formatTimeAgo(story.createdAt),
                style: const TextStyle(color: Color(0xFFD1D5DB), fontSize: 13),
              ),
            ],
          ),
        ),
        if (isOwnStory && onDelete != null) ...[
          if (isDeleting)
            const Padding(
              padding: EdgeInsets.all(12),
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2.4,
                ),
              ),
            )
          else
            IconButton(
              tooltip: 'Story options',
              onPressed: () => _openOptions(context),
              icon: const Icon(
                LucideIcons.moreVertical,
                color: Colors.white,
                size: 24,
              ),
            ),
        ],
        IconButton(
          tooltip: 'Close story',
          onPressed: onClose,
          icon: const Icon(LucideIcons.x, color: Colors.white, size: 28),
        ),
      ],
    );
  }

  Future<void> _openOptions(BuildContext context) async {
    final action = await showPostOptionsSheet(
      context: context,
      options: const [
        PostSheetOption(
          icon: LucideIcons.trash2,
          text: 'Delete story',
          value: 'delete',
          color: Color(0xFFDC2626),
        ),
      ],
    );

    if (action != 'delete' || !context.mounted) return;

    final confirmed = await showDialog<bool>(
      context: context,
      barrierColor: Colors.black54,
      builder: (dialogContext) {
        return DeleteConfirmDialog(
          message: 'Are you sure you want to remove this story?',
          onCancel: () => Navigator.pop(dialogContext, false),
          onDelete: () => Navigator.pop(dialogContext, true),
        );
      },
    );

    if (confirmed == true) onDelete?.call();
  }
}

class StoryMedia extends StatelessWidget {
  const StoryMedia({
    required this.story,
    required this.isActive,
    required this.onVideoDurationReady,
  });

  final Story story;
  final bool isActive;
  final ValueChanged<Duration> onVideoDurationReady;

  @override
  Widget build(BuildContext context) {
    final mediaUrl = ApiConstants.mediaUrl(story.mediaUrl);
    if (mediaUrl.isEmpty) return const _StoryMediaError();

    if (story.isVideo) {
      return PostVideoPlayer(
        mediaUrl: mediaUrl,
        autoPlay: isActive,
        showControls: false,
        looping: false,
        fit: BoxFit.contain,
        onDurationReady: onVideoDurationReady,
      );
    }

    return Image.network(
      mediaUrl,
      fit: BoxFit.contain,
      loadingBuilder: (context, child, progress) {
        if (progress == null) return child;
        return const Center(
          child: CircularProgressIndicator(color: Colors.white),
        );
      },
      errorBuilder: (context, error, stackTrace) => const _StoryMediaError(),
    );
  }
}

class _StoryMediaError extends StatelessWidget {
  const _StoryMediaError();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(LucideIcons.imageOff, color: Colors.white70, size: 44),
          SizedBox(height: 12),
          Text(
            'Story media is unavailable',
            style: TextStyle(color: Colors.white70),
          ),
        ],
      ),
    );
  }
}

class StoryProgressBars extends StatelessWidget {
  const StoryProgressBars({
    required this.count,
    required this.currentIndex,
    required this.currentProgress,
  });

  final int count;
  final int currentIndex;
  final double currentProgress;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (var index = 0; index < count; index++) ...[
          if (index > 0) const SizedBox(width: 4),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: LinearProgressIndicator(
                value: _progressFor(index),
                minHeight: 4,
                backgroundColor: Colors.white30,
                valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
              ),
            ),
          ),
        ],
      ],
    );
  }

  double _progressFor(int index) {
    if (index < currentIndex) return 1;
    if (index == currentIndex) return currentProgress.clamp(0, 1);
    return 0;
  }
}
