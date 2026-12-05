import 'package:flutter/material.dart';

import 'package:flutter_basic/core/widgets/reaction_animation.dart';

class ReactionOption {
  const ReactionOption({
    required this.value,
    required this.label,
    required this.assetPath,
    required this.color,
  });

  final String value;
  final String label;
  final String assetPath;
  final Color color;
}

const reactionOptions = [
  ReactionOption(
    value: 'like',
    label: 'Like',
    assetPath: 'assets/reactions/liked_reaction.gif',
    color: Color(0xFF2563EB),
  ),
  ReactionOption(
    value: 'love',
    label: 'Love',
    assetPath: 'assets/reactions/heart_reaction.gif',
    color: Color(0xFFE11D48),
  ),
  ReactionOption(
    value: 'haha',
    label: 'Haha',
    assetPath: 'assets/reactions/haha_raction.gif',
    color: Color(0xFFF59E0B),
  ),
  ReactionOption(
    value: 'wow',
    label: 'Wow',
    assetPath: 'assets/reactions/wow_reaction.gif',
    color: Color(0xFFF59E0B),
  ),
  ReactionOption(
    value: 'sad',
    label: 'Sad',
    assetPath: 'assets/reactions/sad_reaction.gif',
    color: Color(0xFFF59E0B),
  ),
  ReactionOption(
    value: 'angry',
    label: 'Angry',
    assetPath: 'assets/reactions/angry_reaction.gif',
    color: Color(0xFFEA580C),
  ),
];

ReactionOption? findReaction(String value) {
  final normalizedValue = value.trim().toLowerCase();
  for (final reaction in reactionOptions) {
    if (reaction.value == normalizedValue) return reaction;
  }
  return null;
}

Future<ReactionOption?> showReactionPicker(
  BuildContext context, {
  required String selectedValue,
}) {
  final anchor = context.findRenderObject();
  final overlay = Overlay.of(context).context.findRenderObject();
  if (anchor is! RenderBox || overlay is! RenderBox) {
    return Future.value();
  }

  final topLeft = anchor.localToGlobal(Offset.zero, ancestor: overlay);
  const pickerHeight = 58.0;
  final pickerTop = topLeft.dy - pickerHeight - 8;

  return showGeneralDialog<ReactionOption>(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'Close reactions',
    barrierColor: Colors.transparent,
    transitionDuration: const Duration(milliseconds: 150),
    pageBuilder: (dialogContext, animation, secondaryAnimation) {
      return Stack(
        children: [
          Positioned(
            left: 20,
            top: pickerTop,
            height: pickerHeight,
            child: Material(
              color: Colors.white,
              elevation: 12,
              shadowColor: const Color(0x330F172A),
              shape: const StadiumBorder(),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (var index = 0; index < reactionOptions.length; index++)
                      Padding(
                        padding: EdgeInsets.only(left: index == 0 ? 0 : 10),
                        child: _ReactionButton(
                          reaction: reactionOptions[index],
                          isSelected:
                              reactionOptions[index].value == selectedValue,
                          onTap: () => Navigator.pop(
                            dialogContext,
                            reactionOptions[index],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ],
      );
    },
  );
}

class _ReactionButton extends StatelessWidget {
  const _ReactionButton({
    required this.reaction,
    required this.isSelected,
    required this.onTap,
  });

  final ReactionOption reaction;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: reaction.label,
      child: Semantics(
        button: true,
        selected: isSelected,
        label: reaction.label,
        child: InkWell(
          onTap: onTap,
          customBorder: const CircleBorder(),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            width: 38,
            height: 38,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: reaction.color.withValues(alpha: isSelected ? 0.20 : 0.12),
              border: Border.all(
                color: isSelected ? reaction.color : Colors.transparent,
                width: 2,
              ),
            ),
            child: ReactionAnimation(
              assetPath: reaction.assetPath,
              width: 36,
              height: 36,
            ),
          ),
        ),
      ),
    );
  }
}
