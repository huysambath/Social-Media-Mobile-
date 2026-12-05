import 'package:flutter/foundation.dart';

class VideoPlaybackProvider extends ChangeNotifier {
  static const double minimumVisibleFraction = 0.4;

  final Map<String, double> _visibleFractions = {};
  String? _activeVideoId;
  bool _isPaused = false;

  String? get activeVideoId => _activeVideoId;

  bool isPlaying(String videoId) {
    return !_isPaused && _activeVideoId == videoId;
  }

  void updateVisibility(String videoId, double visibleFraction) {
    _visibleFractions[videoId] = visibleFraction.clamp(0.0, 1.0);
    _selectMostVisibleVideo();
  }

  void removeVideo(String videoId) {
    _visibleFractions.remove(videoId);
    _selectMostVisibleVideo();
  }

  void clearVisibility() {
    _visibleFractions.clear();
    _setActiveVideo(null);
  }

  void pauseAll() {
    if (_isPaused) return;

    _isPaused = true;
    _setActiveVideo(null);
  }

  void resume() {
    if (!_isPaused) return;

    _isPaused = false;
    _selectMostVisibleVideo();
  }

  void _selectMostVisibleVideo() {
    if (_isPaused) {
      _setActiveVideo(null);
      return;
    }

    String? mostVisibleId;
    var highestFraction = minimumVisibleFraction;

    for (final entry in _visibleFractions.entries) {
      if (entry.value >= highestFraction) {
        mostVisibleId = entry.key;
        highestFraction = entry.value;
      }
    }

    _setActiveVideo(mostVisibleId);
  }

  void _setActiveVideo(String? videoId) {
    if (_activeVideoId == videoId) return;

    _activeVideoId = videoId;
    notifyListeners();
  }
}
