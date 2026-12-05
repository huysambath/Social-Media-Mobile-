import 'package:flutter_basic/features/music/models/song.dart';

/// The songs, with the same five tracks the web player uses.
const topSongs = [
  Song(
    title: 'Time to Rise',
    artist: 'VannDa',
    imagePath: 'assets/images/music/time_to_rise.png',
    audioPath: 'assets/music/time_to_rise.mp3',
  ),
  Song(
    title: 'Ma Boo',
    artist: 'Tena',
    imagePath: 'assets/images/music/ma_boo.png',
    audioPath: 'assets/music/ma_boo.mp3',
  ),
  Song(
    title: 'Missed',
    artist: 'Suly Pheng',
    imagePath: 'assets/images/music/missed.png',
    audioPath: 'assets/music/missed.mp3',
  ),
  Song(
    title: 'SORA',
    artist: 'yuuhai',
    imagePath: 'assets/images/music/sora.png',
    audioPath: 'assets/music/sora.mp3',
  ),
  Song(
    title: 'AH TOUR',
    artist: 'G-Mengz',
    imagePath: 'assets/images/music/ah_tour.png',
    audioPath: 'assets/music/ah_tour.mp3',
  ),
];

/// Each playlist borrows one of the real covers, so playing a playlist
/// starts the song behind that cover.
const topPlaylists = [
  Playlist(
    title: 'Khmer Hits Today',
    songCount: 50,
    imagePath: 'assets/images/music/missed.png',
    duration: '3:12:40',
    genre: 'Khmer Pop',
    description: 'The most streamed Khmer songs right now.',
  ),
  Playlist(
    title: 'Chill Khmer Vibes',
    songCount: 35,
    imagePath: 'assets/images/music/ma_boo.png',
    duration: '2:20:10',
    genre: 'Chill',
    description: 'Laid-back Khmer tracks for a relaxed afternoon.',
  ),
  Playlist(
    title: 'Workout Mix',
    songCount: 40,
    imagePath: 'assets/images/music/sora.png',
    duration: '2:45:30',
    genre: 'Fitness',
    description: 'High-energy beats to power through your workout.',
  ),
  Playlist(
    title: 'Night Drive',
    songCount: 30,
    imagePath: 'assets/images/music/time_to_rise.png',
    duration: '1:58:00',
    genre: 'Chill',
    description: 'Smooth tracks for a late-night drive.',
  ),
  Playlist(
    title: 'Acoustic Relax',
    songCount: 25,
    imagePath: 'assets/images/music/ah_tour.png',
    duration: '1:40:15',
    genre: 'Acoustic',
    description: 'Stripped-down acoustic songs to unwind to.',
  ),
];

const newPlaylists = [
  Playlist(
    title: 'Fresh Khmer Releases',
    songCount: 45,
    imagePath: 'assets/images/music/ma_boo.png',
    duration: '2:55:20',
    genre: 'New Releases',
    description: 'The newest Khmer songs, updated every week.',
  ),
  Playlist(
    title: 'Viral Khmer Tracks',
    songCount: 30,
    imagePath: 'assets/images/music/missed.png',
    duration: '1:52:00',
    genre: 'Viral',
    description: 'The songs everyone is sharing right now.',
  ),
  Playlist(
    title: 'Indie Cambodia',
    songCount: 40,
    imagePath: 'assets/images/music/ah_tour.png',
    duration: '2:38:45',
    genre: 'Indie',
    description: 'Independent Cambodian artists worth discovering.',
  ),
  Playlist(
    title: 'Feel Good',
    songCount: 35,
    imagePath: 'assets/images/music/time_to_rise.png',
    duration: '2:15:30',
    genre: 'Feel Good',
    description: 'Upbeat songs to brighten your day.',
  ),
  Playlist(
    title: 'Party Starters',
    songCount: 50,
    imagePath: 'assets/images/music/sora.png',
    duration: '3:20:00',
    genre: 'Party',
    description: 'Turn up the volume and get the party started.',
  ),
];
