import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

import 'package:flutter_basic/features/music/providers/music_player_provider.dart';

const _blue = Color(0xFF2563EB);

String formatTrackTime(Duration value) {
  final minutes = value.inMinutes;
  final seconds = value.inSeconds.remainder(60).toString().padLeft(2, '0');

  return '$minutes:$seconds';
}

/// Compact now playing bar pinned at the bottom of the music page.
class MusicPlayerBar extends StatefulWidget {
  const MusicPlayerBar();

  @override
  State<MusicPlayerBar> createState() => _MusicPlayerBarState();
}

class _MusicPlayerBarState extends State<MusicPlayerBar> {
  /// Set while a drag is in progress, so the thumb follows the finger
  /// instead of snapping back to the playing position.
  double? dragValue;

  @override
  Widget build(BuildContext context) {
    final player = context.watch<MusicPlayerProvider>();
    final song = player.currentSong;
    final sliderValue = dragValue ?? player.progress;
    final shownPosition = dragValue == null
        ? player.position
        : player.duration * dragValue!;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0F0F172A),
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(10, 8, 8, 0),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.asset(
                    song.imagePath,
                    width: 42,
                    height: 42,
                    fit: BoxFit.cover,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        song.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Color(0xFF0F172A),
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 1),
                      Text(
                        song.artist,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Color(0xFF64748B),
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                _SmallIconButton(
                  tooltip: player.isLiked(song)
                      ? 'Remove from My Music'
                      : 'Add to My Music',
                  onPressed: () => player.toggleLike(song),
                  icon: player.isLiked(song)
                      ? Icons.favorite
                      : Icons.favorite_border,
                  color: player.isLiked(song)
                      ? const Color(0xFFE11D48)
                      : const Color(0xFF64748B),
                ),
                _SmallIconButton(
                  tooltip: 'Previous',
                  onPressed: player.playPrevious,
                  icon: LucideIcons.skipBack,
                ),
                _PlayButton(player: player),
                _SmallIconButton(
                  tooltip: 'Next',
                  onPressed: player.playNext,
                  icon: LucideIcons.skipForward,
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(10, 0, 10, 8),
            child: Row(
              children: [
                Text(
                  formatTrackTime(shownPosition),
                  style: const TextStyle(
                    color: Color(0xFF64748B),
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Expanded(
                  child: SliderTheme(
                    data: SliderTheme.of(context).copyWith(
                      trackHeight: 2.5,
                      activeTrackColor: _blue,
                      inactiveTrackColor: const Color(0xFFE2E8F0),
                      thumbColor: _blue,
                      thumbShape: const RoundSliderThumbShape(
                        enabledThumbRadius: 5,
                      ),
                      overlayShape: const RoundSliderOverlayShape(
                        overlayRadius: 12,
                      ),
                    ),
                    child: Slider(
                      value: sliderValue,
                      onChanged: (value) => setState(() => dragValue = value),
                      onChangeEnd: (value) {
                        setState(() => dragValue = null);
                        player.seekToFraction(value);
                      },
                    ),
                  ),
                ),
                Text(
                  formatTrackTime(player.duration),
                  style: const TextStyle(
                    color: Color(0xFF64748B),
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SmallIconButton extends StatelessWidget {
  const _SmallIconButton({
    required this.tooltip,
    required this.onPressed,
    required this.icon,
    this.color = const Color(0xFF475569),
  });

  final String tooltip;
  final VoidCallback onPressed;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: 34,
      child: IconButton(
        tooltip: tooltip,
        onPressed: onPressed,
        padding: EdgeInsets.zero,
        icon: Icon(icon, size: 18, color: color),
      ),
    );
  }
}

class _PlayButton extends StatelessWidget {
  const _PlayButton({required this.player});

  final MusicPlayerProvider player;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: 40,
      child: FilledButton(
        onPressed: player.isLoading ? null : player.togglePlayback,
        style: FilledButton.styleFrom(
          backgroundColor: _blue,
          foregroundColor: Colors.white,
          disabledBackgroundColor: const Color(0xFF9EC4FA),
          padding: EdgeInsets.zero,
          shape: const CircleBorder(),
        ),
        child: player.isLoading
            ? const SizedBox.square(
                dimension: 16,
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2.2,
                ),
              )
            : Icon(
                player.isPlaying
                    ? Icons.pause_rounded
                    : Icons.play_arrow_rounded,
                size: 26,
              ),
      ),
    );
  }
}
