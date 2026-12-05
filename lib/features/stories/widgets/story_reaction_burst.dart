import 'package:flutter/material.dart';

import 'package:flutter_basic/core/widgets/reaction_animation.dart';

class StoryReactionBurst extends StatefulWidget {
  const StoryReactionBurst({required this.assetPath, required this.onComplete});

  final String assetPath;
  final VoidCallback onComplete;

  @override
  State<StoryReactionBurst> createState() => _StoryReactionBurstState();
}

class _StoryReactionBurstState extends State<StoryReactionBurst>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 850),
    );
    _controller.addStatusListener(_handleAnimationStatus);
    _controller.forward();
  }

  void _handleAnimationStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed) widget.onComplete();
  }

  @override
  void dispose() {
    _controller.removeStatusListener(_handleAnimationStatus);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 68,
      height: 190,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          return Stack(
            alignment: Alignment.bottomCenter,
            children: [
              for (var index = 0; index < 2; index++)
                _FloatingReaction(
                  assetPath: widget.assetPath,
                  animationValue: _controller.value,
                  index: index,
                ),
            ],
          );
        },
      ),
    );
  }
}

class _FloatingReaction extends StatelessWidget {
  const _FloatingReaction({
    required this.assetPath,
    required this.animationValue,
    required this.index,
  });

  final String assetPath;
  final double animationValue;
  final int index;

  @override
  Widget build(BuildContext context) {
    final delay = index * 0.16;
    final progress = ((animationValue - delay) / (1 - delay))
        .clamp(0.0, 1.0)
        .toDouble();
    final fadeOut = ((1 - progress) / 0.28).clamp(0.0, 1.0).toDouble();
    final fadeIn = (progress / 0.12).clamp(0.0, 1.0).toDouble();
    var opacity = fadeIn;
    if (fadeOut < opacity) opacity = fadeOut;
    final horizontalMovement = index == 0 ? -10.0 : 9.0;

    return Transform.translate(
      offset: Offset(
        horizontalMovement * progress,
        -progress * (105 + index * 24),
      ),
      child: Opacity(
        opacity: opacity,
        child: Transform.scale(
          scale: 0.64 + (progress * 0.28),
          child: ReactionAnimation(assetPath: assetPath, width: 50, height: 50),
        ),
      ),
    );
  }
}
