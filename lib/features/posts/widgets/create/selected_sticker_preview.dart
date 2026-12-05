import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'package:flutter_basic/features/posts/widgets/post_stickers.dart';

class SelectedStickerPreview extends StatelessWidget {
  const SelectedStickerPreview({required this.sticker, required this.onRemove});

  final PostSticker sticker;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: 104,
            height: 104,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: PostStickerAnimation(
              sticker: sticker,
              width: 86,
              height: 86,
            ),
          ),
          Positioned(
            top: -6,
            right: -6,
            child: CircleAvatar(
              radius: 16,
              backgroundColor: Colors.black54,
              child: IconButton(
                padding: EdgeInsets.zero,
                onPressed: onRemove,
                icon: const Icon(LucideIcons.x, size: 18, color: Colors.white),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
