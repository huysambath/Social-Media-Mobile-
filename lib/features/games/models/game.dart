import 'package:flutter/material.dart';

/// One game in the catalogue. The same shape covers the popular list, the
/// friend games and the recommendations, so one card can render them all.
class Game {
  const Game({
    required this.id,
    required this.title,
    required this.category,
    required this.imagePath,
    required this.categoryColor,
    this.level = '',
    this.rating = '',
    this.playing = '',
    this.players = '',
    this.friendAvatars = const [],
  });

  final String id;
  final String title;
  final String category;
  final String imagePath;

  /// Tint of the category chip, taken from the web palette.
  final Color categoryColor;

  final String level;
  final String rating;
  final String playing;

  /// Only used by the "Play With Friends" cards.
  final String players;
  final List<String> friendAvatars;
}

// Category chip colours, matching the web version.
const gameBlue = Color(0xFF2563EB);
const gameGreen = Color(0xFF16A34A);
const gameOrange = Color(0xFFEA580C);
const gamePurple = Color(0xFF7C3AED);
const gameTeal = Color(0xFF0D9488);

/// Colour for a difficulty label: easy reads calm, hard reads loud.
Color gameLevelColor(String level) {
  switch (level.toLowerCase()) {
    case 'easy':
      return const Color(0xFF16A34A);
    case 'medium':
      return const Color(0xFFD97706);
    case 'hard':
      return const Color(0xFFDC2626);
    default:
      return const Color(0xFF64748B);
  }
}
