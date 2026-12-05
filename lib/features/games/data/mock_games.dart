import 'package:flutter_basic/features/games/models/game.dart';

/// Sample games used until the games API is ready. Mirrors the web catalogue.
const popularGames = [
  Game(
    id: 'code-quest',
    title: 'Code Quest',
    category: 'Programming',
    categoryColor: gameBlue,
    level: 'Easy',
    imagePath: 'assets/images/game/code_quest.png',
    rating: '4.8',
    playing: '2.4k playing',
  ),
  Game(
    id: 'math-runner',
    title: 'Math Runner',
    category: 'Math',
    categoryColor: gameGreen,
    level: 'Medium',
    imagePath: 'assets/images/game/Math_runner.png',
    rating: '4.7',
    playing: '3.1k playing',
  ),
  Game(
    id: 'word-master',
    title: 'Word Master',
    category: 'English',
    categoryColor: gameOrange,
    level: 'Easy',
    imagePath: 'assets/images/game/word_master.png',
    rating: '4.6',
    playing: '1.8k playing',
  ),
  Game(
    id: 'ui-puzzle',
    title: 'UI Puzzle',
    category: 'Design',
    categoryColor: gamePurple,
    level: 'Hard',
    imagePath: 'assets/images/game/ui_puzzle.png',
    rating: '4.9',
    playing: '956 playing',
  ),
];

const friendGames = [
  Game(
    id: 'code-battle',
    title: 'Code Battle',
    category: 'Programming',
    categoryColor: gameBlue,
    imagePath: 'assets/images/game/code_battle.png',
    players: '2-4 Players',
    friendAvatars: [
      'assets/images/bath.png',
      'assets/images/chit.png',
      'assets/images/dymond.png',
    ],
  ),
  Game(
    id: 'math-duel',
    title: 'Math Duel',
    category: 'Math',
    categoryColor: gameGreen,
    imagePath: 'assets/images/game/math_duel.png',
    players: '2 Players',
    friendAvatars: ['assets/images/visal.png'],
  ),
];

const recommendedGames = [
  Game(
    id: 'css-challenge',
    title: 'CSS Challenge',
    category: 'Design',
    categoryColor: gamePurple,
    level: 'Easy',
    imagePath: 'assets/images/game/css_challenge.png',
    playing: '1.2k',
  ),
  Game(
    id: 'javascript-quiz',
    title: 'JavaScript Quiz',
    category: 'Programming',
    categoryColor: gameBlue,
    level: 'Medium',
    imagePath: 'assets/images/game/js_quiz.png',
    playing: '2.7k',
  ),
  Game(
    id: 'memory-match',
    title: 'Memory Match',
    category: 'Science',
    categoryColor: gameTeal,
    level: 'Easy',
    imagePath: 'assets/images/game/memory_match.png',
    playing: '3.5k',
  ),
  Game(
    id: 'english-vocabulary',
    title: 'English Vocabulary',
    category: 'English',
    categoryColor: gameOrange,
    level: 'Easy',
    imagePath: 'assets/images/game/english_vocab.png',
    playing: '1.9k',
  ),
];

/// The chips in the filter row.
const gameCategories = [
  'All',
  'Programming',
  'Math',
  'English',
  'Design',
  'Science',
];

const gameLevels = ['All Levels', 'Easy', 'Medium', 'Hard'];
