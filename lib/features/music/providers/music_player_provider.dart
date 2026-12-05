import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';

import 'package:flutter_basic/features/music/data/mock_music.dart';
import 'package:flutter_basic/features/music/models/song.dart';

/// Holds what is playing, so the player bar and the song list agree.
///
/// Playback runs through [AudioPlayer], which reads the bundled mp3 files.
/// Keeping it in one provider means the music carries on while you move
/// around the app.
class MusicPlayerProvider extends ChangeNotifier {
  MusicPlayerProvider() {
    _listenToPlayer();
  }

  final AudioPlayer _player = AudioPlayer();
  final List<StreamSubscription<dynamic>> _subscriptions = [];

  int _currentIndex = 0;
  bool _isPlaying = false;
  bool _isLoading = false;
  // True once a song has been handed to the player, so the buttons know
  // whether to start a song or just pause and resume the one already loaded.
  bool _hasSong = false;
  bool _isShuffling = false;
  bool _isRepeating = false;
  double _volume = 0.7;

  Duration _position = Duration.zero;
  Duration _duration = Duration.zero;

  final Set<String> _likedTitles = {};
  final List<Song> _history = [];

  List<Song> get songs => topSongs;
  Song get currentSong => topSongs[_currentIndex];
  bool get isPlaying => _isPlaying;
  bool get isLoading => _isLoading;
  bool get isShuffling => _isShuffling;
  bool get isRepeating => _isRepeating;
  double get volume => _volume;
  Duration get position => _position;
  Duration get duration => _duration;

  List<Song> get likedSongs {
    return topSongs.where((song) => _likedTitles.contains(song.title)).toList();
  }

  List<Song> get history => List.unmodifiable(_history);

  bool isLiked(Song song) => _likedTitles.contains(song.title);

  /// Only true once something has actually been loaded, so nothing is
  /// highlighted as "current" before the first play.
  bool isCurrent(Song song) => _hasSong && song.title == currentSong.title;

  double get progress {
    final total = _duration.inMilliseconds;
    if (total <= 0) return 0;

    return (_position.inMilliseconds / total).clamp(0, 1);
  }

  void _listenToPlayer() {
    _subscriptions.addAll([
      _player.onDurationChanged.listen((value) {
        _duration = value;
        notifyListeners();
      }),
      _player.onPositionChanged.listen((value) {
        _position = value;
        notifyListeners();
      }),
      _player.onPlayerStateChanged.listen((state) {
        _isPlaying = state == PlayerState.playing;
        notifyListeners();
      }),
      // Repeat is handled by the release mode, so this only fires when the
      // track should hand over to the next one.
      _player.onPlayerComplete.listen((_) {
        if (_isRepeating) return;

        playNext();
      }),
    ]);
  }

  void toggleLike(Song song) {
    if (!_likedTitles.remove(song.title)) {
      _likedTitles.add(song.title);
    }

    notifyListeners();
  }

  void toggleShuffle() {
    _isShuffling = !_isShuffling;
    notifyListeners();
  }

  Future<void> toggleRepeat() async {
    _isRepeating = !_isRepeating;
    await _player.setReleaseMode(
      _isRepeating ? ReleaseMode.loop : ReleaseMode.stop,
    );
    notifyListeners();
  }

  Future<void> setVolume(double value) async {
    _volume = value.clamp(0, 1);
    await _player.setVolume(_volume);
    notifyListeners();
  }

  /// Plays the given song. Tapping the song already playing pauses it.
  Future<void> playSong(Song song) async {
    final index = topSongs.indexWhere((item) => item.title == song.title);
    if (index == -1) return;

    if (index == _currentIndex && _hasSong) {
      await togglePlayback();
      return;
    }

    _currentIndex = index;
    await _play();
  }

  Future<void> togglePlayback() async {
    // Nothing loaded yet, so the first tap starts the current song.
    if (!_hasSong) {
      await _play();
      return;
    }

    if (_isPlaying) {
      await _player.pause();
    } else {
      await _player.resume();
    }
  }

  Future<void> playNext() async {
    _currentIndex = _isShuffling
        ? _randomIndex()
        : (_currentIndex + 1) % topSongs.length;

    await _play();
  }

  Future<void> playPrevious() async {
    // Past the first few seconds, back means "start this song again".
    if (_position.inSeconds > 3) {
      await seek(Duration.zero);
      return;
    }

    _currentIndex = _isShuffling
        ? _randomIndex()
        : (_currentIndex - 1 + topSongs.length) % topSongs.length;

    await _play();
  }

  Future<void> seek(Duration target) async {
    await _player.seek(target);
    _position = target;
    notifyListeners();
  }

  Future<void> seekToFraction(double fraction) async {
    final total = _duration.inMilliseconds;
    if (total <= 0) return;

    await seek(Duration(milliseconds: (total * fraction).round()));
  }

  int _randomIndex() {
    if (topSongs.length < 2) return 0;

    // A different track than the current one, without pulling in a random
    // number generator dependency.
    final offset = 1 + DateTime.now().microsecond % (topSongs.length - 1);

    return (_currentIndex + offset) % topSongs.length;
  }

  Future<void> _play() async {
    _isLoading = true;
    _position = Duration.zero;
    _duration = Duration.zero;
    notifyListeners();

    try {
      await _player.setReleaseMode(
        _isRepeating ? ReleaseMode.loop : ReleaseMode.stop,
      );
      // AssetSource already looks inside assets/, so that prefix comes off.
      await _player.play(
        AssetSource(_assetKey(currentSong.audioPath)),
        volume: _volume,
      );

      _hasSong = true;
      _addToHistory(currentSong);
    } catch (error) {
      // A track that will not load leaves the bar paused rather than
      // throwing while the screen is open, but the reason still gets
      // printed so a broken song is not a silent mystery.
      _hasSong = false;
      debugPrint('Could not play ${currentSong.title}: $error');
    }

    _isLoading = false;
    notifyListeners();
  }

  String _assetKey(String path) {
    const prefix = 'assets/';

    return path.startsWith(prefix) ? path.substring(prefix.length) : path;
  }

  void _addToHistory(Song song) {
    _history
      ..removeWhere((item) => item.title == song.title)
      ..insert(0, song);
  }

  @override
  void dispose() {
    for (final subscription in _subscriptions) {
      subscription.cancel();
    }
    _player.dispose();
    super.dispose();
  }
}
