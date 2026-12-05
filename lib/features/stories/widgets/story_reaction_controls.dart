import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'package:flutter_basic/features/stories/models/story.dart';
import 'package:flutter_basic/core/widgets/reaction_animation.dart';
import 'package:flutter_basic/core/widgets/reaction_picker.dart';

class StoryReactionControls extends StatelessWidget {
  const StoryReactionControls({
    required this.story,
    required this.canReact,
    required this.commentController,
    required this.commentFocusNode,
    required this.onSendComment,
  });

  final Story story;
  final bool canReact;
  final TextEditingController commentController;
  final FocusNode commentFocusNode;
  final VoidCallback onSendComment;

  @override
  Widget build(BuildContext context) {
    final caption = story.caption?.trim() ?? '';

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (caption.isNotEmpty) ...[
          _StoryCaption(caption: caption),
          const SizedBox(height: 10),
        ],
        Align(
          alignment: Alignment.centerRight,
          child: _StoryCounts(story: story),
        ),
        if (canReact) ...[
          const SizedBox(height: 8),
          _StoryCommentComposer(
            controller: commentController,
            focusNode: commentFocusNode,
            onSend: onSendComment,
          ),
        ],
      ],
    );
  }
}

class _StoryCaption extends StatelessWidget {
  const _StoryCaption({required this.caption});

  final String caption;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
      decoration: BoxDecoration(
        color: const Color(0x99000000),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        caption,
        textAlign: TextAlign.center,
        style: const TextStyle(color: Colors.white, fontSize: 16),
      ),
    );
  }
}

class _StoryCounts extends StatelessWidget {
  const _StoryCounts({required this.story});

  final Story story;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: const Color(0x99080B10),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white24),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _Metric(icon: LucideIcons.eye, value: story.viewCount),
          const _MetricDivider(),
          _ReactionMetric(story: story),
        ],
      ),
    );
  }
}

class _MetricDivider extends StatelessWidget {
  const _MetricDivider();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1,
      height: 18,
      margin: const EdgeInsets.symmetric(horizontal: 10),
      color: Colors.white24,
    );
  }
}

class _Metric extends StatelessWidget {
  const _Metric({required this.icon, required this.value});

  final IconData icon;
  final int value;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: Colors.white, size: 18),
        const SizedBox(width: 6),
        Text('$value', style: _countStyle),
      ],
    );
  }
}

class _ReactionMetric extends StatelessWidget {
  const _ReactionMetric({required this.story});

  final Story story;

  @override
  Widget build(BuildContext context) {
    final reaction = findReaction(story.reactionType);
    final countText = reaction == null
        ? '${story.reactCount}'
        : '${reaction.label} · ${story.reactCount}';

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (reaction == null)
          const Icon(LucideIcons.heart, color: Color(0xFFFB7185), size: 18)
        else
          ReactionAnimation(
            assetPath: reaction.assetPath,
            width: 22,
            height: 22,
          ),
        const SizedBox(width: 6),
        Text(countText, style: _countStyle),
      ],
    );
  }
}

class _StoryCommentComposer extends StatelessWidget {
  const _StoryCommentComposer({
    required this.controller,
    required this.focusNode,
    required this.onSend,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final VoidCallback onSend;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 360),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(28),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
            child: Container(
              padding: const EdgeInsets.fromLTRB(18, 3, 5, 3),
              decoration: BoxDecoration(
                color: const Color(0x99080B10),
                borderRadius: BorderRadius.circular(28),
                border: Border.all(color: Colors.white38),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: controller,
                      focusNode: focusNode,
                      keyboardAppearance: Brightness.dark,
                      textInputAction: TextInputAction.send,
                      minLines: 1,
                      maxLines: 3,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                      ),
                      cursorColor: Colors.white,
                      decoration: const InputDecoration(
                        hintText: 'Write a comment...',
                        hintStyle: TextStyle(
                          color: Colors.white70,
                          fontWeight: FontWeight.w500,
                        ),
                        border: InputBorder.none,
                        isDense: true,
                        contentPadding: EdgeInsets.symmetric(vertical: 12),
                      ),
                      onSubmitted: (_) {
                        if (controller.text.trim().isNotEmpty) {
                          onSend();
                        }
                      },
                    ),
                  ),
                  ValueListenableBuilder<TextEditingValue>(
                    valueListenable: controller,
                    builder: (context, value, child) {
                      final canSend = value.text.trim().isNotEmpty;

                      return IconButton(
                        tooltip: 'Send comment',
                        onPressed: canSend ? onSend : null,
                        style: IconButton.styleFrom(
                          backgroundColor: canSend
                              ? const Color(0xFF2563EB)
                              : Colors.white12,
                          disabledForegroundColor: Colors.white38,
                          foregroundColor: Colors.white,
                          minimumSize: const Size(40, 40),
                          shape: const CircleBorder(),
                        ),
                        icon: const Icon(LucideIcons.send, size: 19),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class StoryReactionRail extends StatelessWidget {
  const StoryReactionRail({
    required this.story,
    required this.isUpdating,
    required this.onSelectReaction,
  });

  final Story story;
  final bool isUpdating;
  final ValueChanged<String> onSelectReaction;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(30),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Container(
          width: 58,
          padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 7),
          decoration: BoxDecoration(
            color: const Color(0x99080B10),
            borderRadius: BorderRadius.circular(30),
            border: Border.all(color: Colors.white24),
            boxShadow: const [
              BoxShadow(
                color: Color(0x55000000),
                blurRadius: 18,
                offset: Offset(0, 7),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final reaction in reactionOptions)
                _ReactionButton(
                  reaction: reaction,
                  isSelected:
                      story.isLiked && story.reactionType == reaction.value,
                  onTap: isUpdating
                      ? null
                      : () => onSelectReaction(reaction.value),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ReactionButton extends StatelessWidget {
  const _ReactionButton({
    required this.reaction,
    required this.isSelected,
    required this.onTap,
  });

  final ReactionOption reaction;
  final bool isSelected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final selectedColor = reaction.color.withValues(alpha: 0.22);
    final selectedBorder = reaction.color.withValues(alpha: 0.9);

    return SizedBox(
      width: 48,
      height: 48,
      child: Tooltip(
        message: reaction.label,
        child: Semantics(
          button: true,
          selected: isSelected,
          label: 'React ${reaction.label}',
          child: InkWell(
            onTap: onTap,
            customBorder: const CircleBorder(),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 160),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isSelected ? selectedColor : Colors.transparent,
                border: Border.all(
                  color: isSelected ? selectedBorder : Colors.transparent,
                  width: 1.5,
                ),
                boxShadow: isSelected
                    ? [
                        BoxShadow(
                          color: reaction.color.withValues(alpha: 0.28),
                          blurRadius: 10,
                        ),
                      ]
                    : null,
              ),
              child: AnimatedScale(
                duration: const Duration(milliseconds: 160),
                scale: isSelected ? 1.08 : 0.96,
                child: ReactionAnimation(
                  assetPath: reaction.assetPath,
                  width: 38,
                  height: 38,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

const _countStyle = TextStyle(
  color: Colors.white,
  fontSize: 14,
  fontWeight: FontWeight.w700,
);
