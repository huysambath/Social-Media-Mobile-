import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

/// Describes an animated sticker that can be attached to a post.
class PostSticker {
  const PostSticker({
    required this.token,
    required this.label,
    required this.assetPath,
  });

  final String token;
  final String label;
  final String assetPath;

  String get contentToken {
    return '[[sticker:$token]]';
  }
}

const postStickers = [
  PostSticker(
    token: 'ai_marketing',
    label: 'Marketing',
    assetPath: 'assets/animations/sticker_ai_marketing.json',
  ),
  PostSticker(
    token: 'chat',
    label: 'Chat',
    assetPath: 'assets/animations/sticker_chat.json',
  ),
  PostSticker(
    token: 'love_cat',
    label: 'Love',
    assetPath: 'assets/animations/sticker_love_cat.json',
  ),
];

final _stickerTokenRegex = RegExp(r'\[\[sticker:([a-z0-9_]+)\]\]');

PostSticker? extractPostSticker(String content) {
  final match = _stickerTokenRegex.firstMatch(content);
  if (match == null) return null;

  final token = match.group(1);
  for (final sticker in postStickers) {
    if (sticker.token == token) return sticker;
  }

  return null;
}

String removePostStickerToken(String content) {
  return content.replaceAll(_stickerTokenRegex, '').trim();
}

class PostStickerAnimation extends StatelessWidget {
  const PostStickerAnimation({
    required this.sticker,
    this.width = 120,
    this.height = 120,
  });

  final PostSticker sticker;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: height,
      child: Lottie.asset(sticker.assetPath, fit: BoxFit.contain),
    );
  }
}
