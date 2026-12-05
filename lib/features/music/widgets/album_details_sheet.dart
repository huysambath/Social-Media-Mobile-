import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

import 'package:flutter_basic/features/music/models/song.dart';
import 'package:flutter_basic/features/music/providers/music_player_provider.dart';

const _blue = Color(0xFF2563EB);

/// Opens the Album Details sheet for [playlist].
///
/// The web shows this in a centre dialog; a phone has more room bottom-up,
/// so the same content slides in as a sheet.
void showAlbumDetails(BuildContext context, Playlist playlist) {
  showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.white,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (_) => AlbumDetailsSheet(playlist: playlist),
  );
}

class AlbumDetailsSheet extends StatelessWidget {
  const AlbumDetailsSheet({required this.playlist});

  final Playlist playlist;

  @override
  Widget build(BuildContext context) {
    final player = context.watch<MusicPlayerProvider>();
    final songs = player.songs;

    return SafeArea(
      child: ConstrainedBox(
        // Leaves the top of the screen showing, so the sheet still reads
        // as something sitting over the music page.
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.85,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _Header(),
            Flexible(
              child: ListView(
                // Hugs the content, so a short album does not leave a tall
                // empty sheet behind it.
                shrinkWrap: true,
                padding: const EdgeInsets.fromLTRB(18, 0, 18, 18),
                children: [
                  _AlbumSummary(playlist: playlist),
                  const SizedBox(height: 16),
                  const Divider(height: 1, color: Color(0xFFE9EDF3)),
                  for (var i = 0; i < songs.length; i++) ...[
                    _TrackRow(
                      number: i + 1,
                      song: songs[i],
                      isCurrent: player.isCurrent(songs[i]),
                      isPlaying: player.isPlaying,
                      onPlay: () => player.playSong(songs[i]),
                    ),
                    const Divider(height: 1, color: Color(0xFFE9EDF3)),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 16, 10, 10),
      child: Row(
        children: [
          const Text(
            'Album Details',
            style: TextStyle(
              color: Color(0xFF0F172A),
              fontSize: 20,
              fontWeight: FontWeight.w900,
            ),
          ),
          const Spacer(),
          IconButton(
            tooltip: 'Close',
            onPressed: () => Navigator.of(context).pop(),
            icon: const Icon(Icons.close, size: 22, color: Color(0xFF475569)),
          ),
        ],
      ),
    );
  }
}

/// The cover, the title block, and the song count / duration line.
class _AlbumSummary extends StatelessWidget {
  const _AlbumSummary({required this.playlist});

  final Playlist playlist;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.asset(
                playlist.imagePath,
                width: 104,
                height: 104,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    playlist.title,
                    style: const TextStyle(
                      color: Color(0xFF0F172A),
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                      height: 1.2,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          playlist.artist,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Color(0xFF64748B),
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const SizedBox(width: 5),
                      const Icon(Icons.verified, size: 16, color: _blue),
                    ],
                  ),
                  if (playlist.genre.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEFF6FF),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        playlist.genre,
                        style: const TextStyle(
                          color: _blue,
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
        if (playlist.description.isNotEmpty) ...[
          const SizedBox(height: 14),
          Text(
            playlist.description,
            style: const TextStyle(
              color: Color(0xFF334155),
              fontSize: 15,
              height: 1.4,
            ),
          ),
        ],
        const SizedBox(height: 12),
        Row(
          children: [
            _MetaItem(
              icon: LucideIcons.music,
              label: '${playlist.songCount} Songs',
            ),
            if (playlist.duration.isNotEmpty) ...[
              const SizedBox(width: 20),
              _MetaItem(icon: LucideIcons.clock, label: playlist.duration),
            ],
          ],
        ),
      ],
    );
  }
}

class _MetaItem extends StatelessWidget {
  const _MetaItem({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 15, color: const Color(0xFF64748B)),
        const SizedBox(width: 6),
        Text(
          label,
          style: const TextStyle(
            color: Color(0xFF475569),
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

/// One numbered track: 1  Time to Rise ....... VannDa  (play)
class _TrackRow extends StatelessWidget {
  const _TrackRow({
    required this.number,
    required this.song,
    required this.isCurrent,
    required this.isPlaying,
    required this.onPlay,
  });

  final int number;
  final Song song;
  final bool isCurrent;
  final bool isPlaying;
  final VoidCallback onPlay;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onPlay,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          children: [
            SizedBox(
              width: 24,
              child: Text(
                '$number',
                style: const TextStyle(
                  color: Color(0xFF94A3B8),
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                song.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: isCurrent ? _blue : const Color(0xFF0F172A),
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Text(
              song.artist,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Color(0xFF64748B),
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(width: 10),
            _PlayCircle(isPaused: isCurrent && isPlaying, onPressed: onPlay),
          ],
        ),
      ),
    );
  }
}

class _PlayCircle extends StatelessWidget {
  const _PlayCircle({required this.isPaused, required this.onPressed});

  final bool isPaused;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 34,
      height: 34,
      child: FilledButton(
        onPressed: onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: _blue,
          foregroundColor: Colors.white,
          padding: EdgeInsets.zero,
          shape: const CircleBorder(),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
        child: Icon(
          isPaused ? Icons.pause_rounded : Icons.play_arrow_rounded,
          size: 20,
        ),
      ),
    );
  }
}
