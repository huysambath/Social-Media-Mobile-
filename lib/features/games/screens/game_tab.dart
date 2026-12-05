import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'package:flutter_basic/features/games/data/mock_games.dart';
import 'package:flutter_basic/features/games/models/game.dart';
import 'package:flutter_basic/features/games/widgets/game_cards.dart';
import 'package:flutter_basic/features/games/widgets/game_filter_bar.dart';

/// The games tab: the same sections as the web page, stacked for a phone.
class GameTab extends StatefulWidget {
  const GameTab();

  @override
  State<GameTab> createState() => _GameTabState();
}

class _GameTabState extends State<GameTab> {
  final searchController = TextEditingController();

  String searchQuery = '';
  String selectedCategory = gameCategories.first;
  String selectedLevel = gameLevels.first;

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  // Search, category and level, applied to any of the three lists.
  List<Game> visibleGames(List<Game> games) {
    final query = searchQuery.trim().toLowerCase();

    return games.where((game) {
      final matchesCategory =
          selectedCategory == gameCategories.first ||
          game.category == selectedCategory;
      if (!matchesCategory) return false;

      // Friend games carry no level, so a level filter hides them all.
      final matchesLevel =
          selectedLevel == gameLevels.first || game.level == selectedLevel;
      if (!matchesLevel) return false;

      if (query.isEmpty) return true;

      return game.title.toLowerCase().contains(query) ||
          game.category.toLowerCase().contains(query);
    }).toList();
  }

  void openGame(Game game) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        content: Text('${game.title} is not playable yet'),
      ),
    );
  }

  bool get hasActiveFilters =>
      selectedCategory != gameCategories.first ||
      selectedLevel != gameLevels.first ||
      searchQuery.trim().isNotEmpty;

  void clearFilters() {
    setState(() {
      searchQuery = '';
      selectedCategory = gameCategories.first;
      selectedLevel = gameLevels.first;
      searchController.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final popular = visibleGames(popularGames);
    final friends = visibleGames(friendGames);
    final recommended = visibleGames(recommendedGames);
    final resultCount = popular.length + friends.length + recommended.length;
    final hasResults = resultCount > 0;

    // No scroll view here: the course tab already scrolls this content.
    return ColoredBox(
      color: const Color(0xFFF7FAFF),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            GameFilterBar(
              controller: searchController,
              categories: gameCategories,
              levels: gameLevels,
              selectedCategory: selectedCategory,
              selectedLevel: selectedLevel,
              onSearchChanged: (value) => setState(() => searchQuery = value),
              onCategoryChanged: (value) =>
                  setState(() => selectedCategory = value),
              onLevelChanged: (value) => setState(() => selectedLevel = value),
            ),
            if (hasActiveFilters) ...[
              const SizedBox(height: 10),
              _ActiveFiltersBar(
                resultCount: resultCount,
                onClear: clearFilters,
              ),
            ],
            const SizedBox(height: 22),
            if (!hasResults)
              _GamesEmptyState(onClear: clearFilters)
            else if (hasActiveFilters) ...[
              // Filtering flattens everything into one grid, matching the
              // web behaviour: a "Results" list instead of three sections
              // each independently (and confusingly) filtered down.
              const Text(
                'Results',
                style: TextStyle(
                  color: Color(0xFF0F172A),
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 12),
              _GameGrid(
                cards: [
                  for (final game in popular)
                    GameCard(game: game, onPlay: () => openGame(game)),
                  for (final game in friends)
                    FriendGameCard(game: game, onJoin: () => openGame(game)),
                  for (final game in recommended)
                    GameCard(
                      game: game,
                      onPlay: () => openGame(game),
                      showRating: false,
                      playLabel: 'Play',
                    ),
                ],
              ),
            ] else ...[
              if (popular.isNotEmpty) ...[
                GameSectionHeader(title: 'Popular Games', onViewAll: () {}),
                const SizedBox(height: 12),
                _GameGrid(
                  cards: [
                    for (final game in popular)
                      GameCard(game: game, onPlay: () => openGame(game)),
                  ],
                ),
                const SizedBox(height: 24),
              ],
              if (friends.isNotEmpty) ...[
                GameSectionHeader(title: 'Play With Friends', onViewAll: () {}),
                const SizedBox(height: 12),
                _GameGrid(
                  cards: [
                    for (final game in friends)
                      FriendGameCard(game: game, onJoin: () => openGame(game)),
                  ],
                ),
                const SizedBox(height: 24),
              ],
              if (recommended.isNotEmpty) ...[
                GameSectionHeader(
                  title: 'Recommended For You',
                  onViewAll: () {},
                ),
                const SizedBox(height: 12),
                _GameGrid(
                  cards: [
                    for (final game in recommended)
                      GameCard(
                        game: game,
                        onPlay: () => openGame(game),
                        showRating: false,
                        playLabel: 'Play',
                      ),
                  ],
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }
}

/// Two cards per row, the phone version of the web's four-column grid.
class _GameGrid extends StatelessWidget {
  const _GameGrid({required this.cards});

  final List<Widget> cards;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (var index = 0; index < cards.length; index += 2) ...[
          if (index > 0) const SizedBox(height: 14),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: cards[index]),
                const SizedBox(width: 14),
                if (index + 1 < cards.length)
                  Expanded(child: cards[index + 1])
                else
                  const Expanded(child: SizedBox()),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

/// Shown once a search or filter is active, so the result count is obvious.
class _ActiveFiltersBar extends StatelessWidget {
  const _ActiveFiltersBar({required this.resultCount, required this.onClear});

  final int resultCount;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            '$resultCount ${resultCount == 1 ? 'result' : 'results'} found',
            style: const TextStyle(
              color: Color(0xFF475569),
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        TextButton.icon(
          onPressed: onClear,
          style: TextButton.styleFrom(
            foregroundColor: const Color(0xFF2563EB),
            padding: const EdgeInsets.symmetric(horizontal: 6),
            minimumSize: Size.zero,
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          icon: const Icon(LucideIcons.x, size: 14),
          label: const Text(
            'Clear filters',
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800),
          ),
        ),
      ],
    );
  }
}

class _GamesEmptyState extends StatelessWidget {
  const _GamesEmptyState({required this.onClear});

  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 50),
      child: Center(
        child: Column(
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: const Color(0xFFEFF4FF),
                borderRadius: BorderRadius.circular(18),
              ),
              child: const Icon(
                LucideIcons.searchX,
                color: Color(0xFF2563EB),
                size: 28,
              ),
            ),
            const SizedBox(height: 14),
            const Text(
              'No games found',
              style: TextStyle(
                color: Color(0xFF0F172A),
                fontSize: 16,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Try a different search term or filter.',
              style: TextStyle(color: Color(0xFF6B7280), fontSize: 13.5),
            ),
            const SizedBox(height: 16),
            TextButton(
              onPressed: onClear,
              style: TextButton.styleFrom(
                foregroundColor: const Color(0xFF2563EB),
              ),
              child: const Text(
                'Clear filters',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
