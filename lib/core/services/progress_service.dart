import 'package:material_ui/material_ui.dart';

import '../games/game_types.dart';
import '../scoring/score.dart';

class LevelRecord {
  const LevelRecord({
    required this.stars,
    required this.bestScore,
    required this.bestMoves,
    required this.bestTime,
  });

  final int stars; // 1 a 3
  final int bestScore;
  final int bestMoves;
  final Duration bestTime;

  Map<String, Object?> toJson() => {
        's': stars,
        'p': bestScore,
        'm': bestMoves,
        't': bestTime.inMilliseconds,
      };

  factory LevelRecord.fromJson(Map<String, Object?> j) => LevelRecord(
        stars: j['s'] as int,
        bestScore: j['p'] as int,
        bestMoves: j['m'] as int,
        bestTime: Duration(milliseconds: j['t'] as int),
      );
}

class PlayerStats {
  const PlayerStats({
    this.gamesPlayed = 0,
    this.levelsCompleted = 0,
    this.totalPlayTime = Duration.zero,
    this.bestEndlessScore = 0,
    this.dailyStreak = 0,
  });

  final int gamesPlayed;
  final int levelsCompleted;
  final Duration totalPlayTime;
  final int bestEndlessScore;
  final int dailyStreak;
}

/// Progresso de campanha, recordes e estatísticas.
abstract interface class ProgressService implements Listenable {
  LevelRecord? level(String gameId, Difficulty d, int level);
  int completedCount(String gameId, Difficulty d);
  bool isUnlocked(String gameId, Difficulty d);

  /// Maior fase que o jogador pode abrir nesta dificuldade (1..50).
  int highestOpenLevel(String gameId, Difficulty d);

  PlayerStats get stats;

  Future<void> record(GameResult result, {int stars});
}
