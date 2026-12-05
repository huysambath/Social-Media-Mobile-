import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

import 'package:flutter_basic/features/music/data/mock_music.dart';
import 'package:flutter_basic/features/music/models/song.dart';
import 'package:flutter_basic/features/music/providers/music_player_provider.dart';
import 'package:flutter_basic/features/music/widgets/album_details_sheet.dart';
import 'package:flutter_basic/features/music/widgets/music_player_bar.dart';
import 'package:flutter_basic/features/music/widgets/music_widgets.dart';

class MusicScreen extends StatefulWidget {
  const MusicScreen();

  @override
  State<MusicScreen> createState() => _MusicScreenState();
}

class _MusicScreenState extends State<MusicScreen> {
  static const _collapsedSongCount = 4;

  final searchController = TextEditingController();

  String selectedMenu = 'Popular';
  String searchQuery = '';
  bool showAllSongs = false;

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  List<Song> songsFor(MusicPlayerProvider player) {
    final source = switch (selectedMenu) {
      'My Music' => player.likedSongs,
      'History' => player.history,
      _ => player.songs,
    };

    final query = searchQuery.trim().toLowerCase();
    if (query.isEmpty) return source;

    return source.where((song) {
      return song.title.toLowerCase().contains(query) ||
          song.artist.toLowerCase().contains(query);
    }).toList();
  }

  String get emptyMessage {
    if (searchQuery.trim().isNotEmpty) return 'No songs found.';

    return switch (selectedMenu) {
      'My Music' => 'Songs you like show up here.',
      'History' => 'Songs you played show up here.',
      _ => 'No songs yet.',
    };
  }

  @override
  Widget build(BuildContext context) {
    final player = context.watch<MusicPlayerProvider>();
    final songs = songsFor(player);
    final visibleSongs = showAllSongs
        ? songs
        : songs.take(_collapsedSongCount).toList();

    return ColoredBox(
      color: const Color(0xFFF7FAFF),
      child: SafeArea(
        bottom: false,
        child: Stack(
          children: [
            ListView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 110),
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              children: [
                buildSearchField(),
                const SizedBox(height: 14),
                MusicMenuTabs(
                  selected: selectedMenu,
                  onSelected: (menu) => setState(() {
                    selectedMenu = menu;
                    showAllSongs = false;
                  }),
                ),
                const SizedBox(height: 20),
                MusicSectionHeader(
                  title: selectedMenu == 'Popular' ? 'Top Songs' : selectedMenu,
                  icon: LucideIcons.chartNoAxesColumn,
                ),
                const SizedBox(height: 12),
                if (visibleSongs.isEmpty)
                  _MusicMessage(text: emptyMessage)
                else
                  for (final song in visibleSongs) ...[
                    SongRow(
                      song: song,
                      isCurrent: player.isCurrent(song),
                      isPlaying: player.isPlaying,
                      isLiked: player.isLiked(song),
                      onPlay: () => player.playSong(song),
                      onToggleLike: () => player.toggleLike(song),
                    ),
                    const SizedBox(height: 10),
                  ],
                if (songs.length > _collapsedSongCount) buildShowMoreButton(),
                const SizedBox(height: 22),
                const MusicSectionHeader(title: 'Top Playlists'),
                const SizedBox(height: 12),
                buildPlaylistRow(topPlaylists),
                const SizedBox(height: 22),
                const MusicSectionHeader(title: 'New Playlists'),
                const SizedBox(height: 12),
                buildPlaylistRow(newPlaylists),
              ],
            ),
            const Positioned(
              left: 16,
              right: 16,
              bottom: 110,
              child: MusicPlayerBar(),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildSearchField() {
    return SizedBox(
      height: 46,
      child: TextField(
        controller: searchController,
        onChanged: (value) => setState(() => searchQuery = value),
        textInputAction: TextInputAction.search,
        style: const TextStyle(
          color: Color(0xFF1D2433),
          fontSize: 15,
          fontWeight: FontWeight.w600,
        ),
        decoration: InputDecoration(
          hintText: 'Search songs, artists...',
          hintStyle: const TextStyle(
            color: Color(0xFF98A2B3),
            fontSize: 15,
            fontWeight: FontWeight.w500,
          ),
          prefixIcon: const Icon(
            LucideIcons.search,
            color: Color(0xFF98A2B3),
            size: 18,
          ),
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(vertical: 12),
          enabledBorder: _fieldBorder(),
          focusedBorder: _fieldBorder(
            color: const Color(0xFF2563EB),
            width: 1.4,
          ),
        ),
      ),
    );
  }

  Widget buildShowMoreButton() {
    return Center(
      child: OutlinedButton.icon(
        onPressed: () => setState(() => showAllSongs = !showAllSongs),
        style: OutlinedButton.styleFrom(
          foregroundColor: const Color(0xFF2563EB),
          side: const BorderSide(color: Color(0xFFBFD4FF)),
          minimumSize: const Size(0, 44),
          padding: const EdgeInsets.symmetric(horizontal: 22),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
        ),
        iconAlignment: IconAlignment.end,
        icon: Icon(
          showAllSongs ? LucideIcons.chevronUp : LucideIcons.chevronDown,
          size: 18,
        ),
        label: Text(showAllSongs ? 'Show less' : 'Show more'),
      ),
    );
  }

  // The web shows five playlists side by side; a phone scrolls through them.
  Widget buildPlaylistRow(List<Playlist> playlists) {
    return SizedBox(
      height: 184,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        clipBehavior: Clip.none,
        itemCount: playlists.length,
        separatorBuilder: (_, _) => const SizedBox(width: 12),
        itemBuilder: (context, index) {
          final playlist = playlists[index];

          return PlaylistCard(
            playlist: playlist,
            onOpen: () => showAlbumDetails(context, playlist),
          );
        },
      ),
    );
  }

  OutlineInputBorder _fieldBorder({
    Color color = const Color(0xFFE2E8F0),
    double width = 1.2,
  }) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: BorderSide(color: color, width: width),
    );
  }
}

class _MusicMessage extends StatelessWidget {
  const _MusicMessage({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 36),
      child: Center(
        child: Text(
          text,
          style: const TextStyle(color: Color(0xFF6B7280), fontSize: 15),
        ),
      ),
    );
  }
}
