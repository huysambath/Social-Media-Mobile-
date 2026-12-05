class Song {
  const Song({
    required this.title,
    required this.artist,
    required this.imagePath,
    required this.audioPath,
  });

  final String title;
  final String artist;
  final String imagePath;
  final String audioPath;
}

class Playlist {
  const Playlist({
    required this.title,
    required this.songCount,
    required this.imagePath,
    this.artist = 'Various Artists',
    this.duration = '',
    this.genre = '',
    this.description = '',
  });

  final String title;
  final int songCount;
  final String imagePath;
  final String artist;
  final String duration;
  final String genre;
  final String description;
}
