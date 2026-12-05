import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:flutter_basic/features/auth/provider/auth_provider.dart';
import 'package:flutter_basic/features/stories/models/story.dart';
import 'package:flutter_basic/features/stories/providers/story_provider.dart';
import 'package:flutter_basic/core/widgets/reaction_picker.dart';
import 'package:flutter_basic/features/stories/widgets/story_reaction_burst.dart';
import 'package:flutter_basic/features/stories/widgets/story_reaction_controls.dart';
import 'package:flutter_basic/features/stories/widgets/story_viewer_widgets.dart';

class StoryViewerScreen extends StatefulWidget {
  const StoryViewerScreen({
    required this.stories,
    required this.initialStoryId,
  });

  final List<Story> stories;
  final int initialStoryId;

  @override
  State<StoryViewerScreen> createState() {
    return _StoryViewerScreenState();
  }
}

class _StoryViewerScreenState extends State<StoryViewerScreen>
    with SingleTickerProviderStateMixin {
  static const storyDuration = Duration(seconds: 5);

  late PageController pageController;
  late AnimationController progressController;
  late TextEditingController commentController;
  late FocusNode commentFocusNode;

  late List<Story> stories;
  int currentIndex = 0;

  final List<_ReactionBurstData> reactionBursts = [];
  final Map<int, Duration> videoDurations = {};
  int nextReactionId = 0;

  @override
  void initState() {
    super.initState();

    stories = groupStoriesByUser(widget.stories);

    currentIndex = stories.indexWhere(
      (story) => story.id == widget.initialStoryId,
    );

    if (currentIndex == -1) {
      currentIndex = 0;
    }

    pageController = PageController(initialPage: currentIndex);
    commentController = TextEditingController();
    commentFocusNode = FocusNode();
    commentFocusNode.addListener(handleCommentFocusChanged);

    progressController = AnimationController(
      vsync: this,
      duration: storyDuration,
    );

    progressController.addStatusListener(onProgressFinished);

    startProgress();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      recordCurrentStoryView();
    });
  }

  // Start the story progress.
  void startProgress() {
    progressController.reset();
    progressController.forward();
  }

  // Automatically show the next story after 5 seconds.
  void onProgressFinished(AnimationStatus status) {
    if (status == AnimationStatus.completed) {
      showNextStory();
    }
  }

  // Show the next story.
  void showNextStory() {
    final isLastStory = currentIndex == stories.length - 1;

    if (isLastStory) {
      Navigator.pop(context);
      return;
    }

    changeStory(currentIndex + 1);
  }

  // Delete the current story, then move on to whatever is left.
  Future<void> deleteCurrentStory(Story story) async {
    progressController.stop();

    final success = await context.read<StoryProvider>().deleteStory(story.id);
    if (!mounted) return;

    if (!success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not delete this story')),
      );
      resumeProgress();
      return;
    }

    stories.removeWhere((item) => item.id == story.id);

    if (stories.isEmpty) {
      Navigator.pop(context);
      return;
    }

    final nextIndex = currentIndex >= stories.length
        ? stories.length - 1
        : currentIndex;
    changeStory(nextIndex);
  }

  // Show the previous story.
  void showPreviousStory() {
    if (currentIndex == 0) {
      startProgress();
      return;
    }

    changeStory(currentIndex - 1);
  }

  // Change the current story.
  void changeStory(int newIndex) {
    progressController.stop();
    commentFocusNode.unfocus();
    commentController.clear();

    setState(() {
      currentIndex = newIndex;
    });

    progressController.duration = storyDurationFor(stories[newIndex]);

    pageController.animateToPage(
      newIndex,
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOut,
    );

    startProgress();
    recordCurrentStoryView();
  }

  Duration storyDurationFor(Story story) {
    return videoDurations[story.id] ?? storyDuration;
  }

  void handleVideoDurationReady(int storyId, Duration duration) {
    if (!mounted || duration <= Duration.zero) return;

    videoDurations[storyId] = duration;
    if (stories[currentIndex].id != storyId) return;
    if (progressController.duration == duration) return;

    final shouldContinue =
        progressController.isAnimating && !commentFocusNode.hasFocus;
    progressController
      ..stop()
      ..duration = duration
      ..value = 0;

    if (shouldContinue) progressController.forward();
  }

  // Put stories from the same user together.
  List<Story> groupStoriesByUser(List<Story> storyList) {
    final Map<int, List<Story>> storyGroups = {};

    for (final story in storyList) {
      storyGroups.putIfAbsent(story.userId, () => []);

      storyGroups[story.userId]!.add(story);
    }

    final List<Story> result = [];

    for (final group in storyGroups.values) {
      result.addAll(group);
    }

    return result;
  }

  // Get all stories belonging to the current user.
  List<Story> get currentUserStories {
    final currentUserId = stories[currentIndex].userId;

    return stories.where((story) {
      return story.userId == currentUserId;
    }).toList();
  }

  // Find the current story position for this user.
  int get currentUserStoryIndex {
    final currentStoryId = stories[currentIndex].id;

    return currentUserStories.indexWhere((story) => story.id == currentStoryId);
  }

  // Swipe left or right.
  void handleHorizontalSwipe(DragEndDetails details) {
    final speed = details.primaryVelocity ?? 0;

    if (speed < -250) {
      showNextStory();
    } else if (speed > 250) {
      showPreviousStory();
    }
  }

  // Select a reaction.
  Future<void> selectReaction(
    StoryProvider provider,
    Story story,
    String reactionType,
  ) async {
    final loggedInUserId = context.read<AuthProvider>().userId;

    if (loggedInUserId == null || loggedInUserId == story.userId) {
      resumeProgress();
      return;
    }

    progressController.stop();

    final isSameReaction = story.isLiked && story.reactionType == reactionType;

    if (!isSameReaction) {
      showReactionAnimation(reactionType);
    }

    bool success;

    if (isSameReaction) {
      success = await provider.toggleStoryReaction(story.id);
    } else {
      success = await provider.reactToStory(story.id, reactionType);
    }

    if (!mounted) {
      return;
    }

    if (!success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not update story reaction')),
      );
    }

    resumeProgress();
  }

  // Continue progress after selecting a reaction.
  void resumeProgress() {
    if (!progressController.isCompleted) {
      progressController.forward();
    }
  }

  void handleCommentFocusChanged() {
    if (commentFocusNode.hasFocus) {
      progressController.stop();
    } else {
      resumeProgress();
    }
  }

  void submitCommentPreview() {
    if (commentController.text.trim().isEmpty) return;

    commentController.clear();
    commentFocusNode.unfocus();
    resumeProgress();
  }

  // Tell the API that the user viewed this story.
  void recordCurrentStoryView() {
    if (!mounted) {
      return;
    }

    final story = stories[currentIndex];
    final loggedInUserId = context.read<AuthProvider>().userId;

    final isMyStory = loggedInUserId == story.userId;
    final storyProvider = context.read<StoryProvider>();

    if (isMyStory) {
      storyProvider.markOwnStorySeen(story.id);
      return;
    }

    storyProvider.markStoryViewed(story.id);
  }

  // Show the reaction animation.
  void showReactionAnimation(String reactionType) {
    final reactionIndex = reactionOptions.indexWhere(
      (reaction) => reaction.value == reactionType,
    );

    if (reactionIndex == -1) {
      return;
    }

    final reaction = reactionOptions[reactionIndex];

    final newReaction = _ReactionBurstData(
      id: nextReactionId,
      reactionIndex: reactionIndex,
      assetPath: reaction.assetPath,
    );

    nextReactionId++;

    setState(() {
      reactionBursts.add(newReaction);
    });
  }

  // Remove the reaction animation after it finishes.
  void removeReactionAnimation(int id) {
    if (!mounted) {
      return;
    }

    setState(() {
      reactionBursts.removeWhere((reaction) => reaction.id == id);
    });
  }

  @override
  void dispose() {
    progressController.removeStatusListener(onProgressFinished);
    progressController.dispose();
    pageController.dispose();
    commentFocusNode.removeListener(handleCommentFocusChanged);
    commentFocusNode.dispose();
    commentController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final loggedInUserId = context.watch<AuthProvider>().userId;
    final storyProvider = context.watch<StoryProvider>();

    final originalStory = stories[currentIndex];

    final currentStory =
        storyProvider.storyById(originalStory.id) ?? originalStory;
    final canReact =
        loggedInUserId != null && loggedInUserId != currentStory.userId;
    final isOwnStory =
        loggedInUserId != null && loggedInUserId == currentStory.userId;

    return Scaffold(
      backgroundColor: Colors.black,
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,

        // Swipe down to close the story.
        onVerticalDragEnd: (details) {
          final speed = details.primaryVelocity ?? 0;

          if (speed > 350) {
            Navigator.pop(context);
          }
        },

        child: Stack(
          fit: StackFit.expand,
          children: [
            buildStoryPages(),

            const _StoryShade(),

            buildHeader(
              currentStory,
              isOwnStory: isOwnStory,
              isDeleting: storyProvider.isStoryDeleting(currentStory.id),
            ),

            buildNavigationAreas(),

            if (canReact) buildReactionRail(storyProvider, currentStory),

            buildReactionControls(
              storyProvider,
              currentStory,
              canReact: canReact,
            ),

            for (final reaction in reactionBursts) buildReactionBurst(reaction),
          ],
        ),
      ),
    );
  }

  // Story image or video pages.
  Widget buildStoryPages() {
    return PageView.builder(
      controller: pageController,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: stories.length,
      itemBuilder: (context, index) {
        final story = stories[index];
        return StoryMedia(
          story: story,
          isActive: index == currentIndex,
          onVideoDurationReady: (duration) {
            handleVideoDurationReady(story.id, duration);
          },
        );
      },
    );
  }

  // Progress bars and user information.
  Widget buildHeader(
    Story story, {
    required bool isOwnStory,
    required bool isDeleting,
  }) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 8, 18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AnimatedBuilder(
              animation: progressController,
              builder: (context, child) {
                return StoryProgressBars(
                  count: currentUserStories.length,
                  currentIndex: currentUserStoryIndex,
                  currentProgress: progressController.value,
                );
              },
            ),

            const SizedBox(height: 12),

            StoryViewerHeader(
              story: story,
              onClose: () {
                Navigator.pop(context);
              },
              isOwnStory: isOwnStory,
              isDeleting: isDeleting,
              onDelete: () => deleteCurrentStory(story),
            ),
          ],
        ),
      ),
    );
  }

  // Invisible left and right areas for navigation.
  Widget buildNavigationAreas() {
    return Positioned(
      top: 140,
      left: 0,
      right: 0,
      bottom: 198,
      child: Row(
        children: [
          // Tap the left side to show the previous story.
          Expanded(
            flex: 3,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: showPreviousStory,
              onHorizontalDragEnd: handleHorizontalSwipe,
            ),
          ),

          // Tap the right side to show the next story.
          Expanded(
            flex: 7,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: showNextStory,
              onHorizontalDragEnd: handleHorizontalSwipe,
            ),
          ),
        ],
      ),
    );
  }

  // Reaction buttons in a vertical rail on the right.
  Widget buildReactionRail(StoryProvider provider, Story story) {
    return Positioned.fill(
      child: SafeArea(
        minimum: const EdgeInsets.fromLTRB(0, 112, 12, 176),
        child: Align(
          alignment: Alignment.centerRight,
          child: StoryReactionRail(
            story: story,
            isUpdating: provider.isReactionUpdating(story.id),
            onSelectReaction: (reactionType) {
              selectReaction(provider, story, reactionType);
            },
          ),
        ),
      ),
    );
  }

  // Story metrics and comment field at the bottom.
  Widget buildReactionControls(
    StoryProvider provider,
    Story story, {
    required bool canReact,
  }) {
    return Positioned.fill(
      child: SafeArea(
        minimum: const EdgeInsets.fromLTRB(12, 0, 12, 12),
        child: Align(
          alignment: Alignment.bottomCenter,
          child: StoryReactionControls(
            story: story,
            canReact: canReact,
            commentController: commentController,
            commentFocusNode: commentFocusNode,
            onSendComment: submitCommentPreview,
          ),
        ),
      ),
    );
  }

  // Reaction animation.
  Widget buildReactionBurst(_ReactionBurstData reaction) {
    final horizontalPosition = -0.8 + (reaction.reactionIndex * 0.4);

    return Positioned.fill(
      child: IgnorePointer(
        child: SafeArea(
          minimum: const EdgeInsets.fromLTRB(12, 0, 12, 50),
          child: Align(
            alignment: Alignment(horizontalPosition, 1),
            child: StoryReactionBurst(
              assetPath: reaction.assetPath,
              onComplete: () {
                removeReactionAnimation(reaction.id);
              },
            ),
          ),
        ),
      ),
    );
  }
}

// Stores information for one reaction animation.
class _ReactionBurstData {
  const _ReactionBurstData({
    required this.id,
    required this.reactionIndex,
    required this.assetPath,
  });

  final int id;
  final int reactionIndex;
  final String assetPath;
}

// Dark gradient at the top and bottom.
class _StoryShade extends StatelessWidget {
  const _StoryShade();

  @override
  Widget build(BuildContext context) {
    return const IgnorePointer(
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0x99000000),
              Colors.transparent,
              Colors.transparent,
              Color(0x99000000),
            ],
            stops: [0, 0.25, 0.7, 1],
          ),
        ),
      ),
    );
  }
}
