import 'package:material_ui/material_ui.dart';

import '../games/game_types.dart';
import '../scoring/score.dart';
import '../services/progress_service.dart';
import '../storage/key_value_store.dart';

/// Progresso salvo no aparelho a cada resultado.
class LocalProgressService extends ChangeNotifier implements ProgressService {
  LocalProgressService._(this._store, this._levels, this._stats);

  static const _levelsKey = 'progress.levels.v1';
  static const _statsKey = 'progress.stats.v1';

  /// Fases concluídas na dificuldade anterior para liberar a próxima.
  static const unlockThreshold = 10;

  final KeyValueStore _store;
  final Map<String, LevelRecord> _levels;
  Map<String, Object?> _stats;

  static LocalProgressService load(KeyValueStore store) {
    final levels = <String, LevelRecord>{};
    final raw = store.getJson(_levelsKey);
    if (raw is Map<String, Object?>) {
      raw.forEach((k, v) {
        if (v is Map<String, Object?>) levels[k] = LevelRecord.fromJson(v);
      });
    }
    final stats = store.getJson(_statsKey);
    return LocalProgressService._(
        store, levels, stats is Map<String, Object?> ? stats : {});
  }

  static String _k(String game, Difficulty d, int level) =>
      '$game/${d.name}/$level';

  @override
  LevelRecord? level(String gameId, Difficulty d, int level) =>
      _levels[_k(gameId, d, level)];

  @override
  int completedCount(String gameId, Difficulty d) {
    final prefix = '$gameId/${d.name}/';
    return _levels.keys.where((k) => k.startsWith(prefix)).length;
  }

  @override
  bool isUnlocked(String gameId, Difficulty d) {
    if (d == Difficulty.easy) return true;
    final previous = Difficulty.values[d.index - 1];
    return completedCount(gameId, previous) >= unlockThreshold;
  }

  @override
  int highestOpenLevel(String gameId, Difficulty d) {
    var n = 1;
    while (n < levelsPerDifficulty && level(gameId, d, n) != null) {
      n++;
    }
    return n;
  }

  @override
  PlayerStats get stats => PlayerStats(
        gamesPlayed: (_stats['games'] as int?) ?? 0,
        levelsCompleted: _levels.length,
        totalPlayTime: Duration(milliseconds: (_stats['timeMs'] as int?) ?? 0),
        bestEndlessScore: (_stats['bestEndless'] as int?) ?? 0,
        dailyStreak: (_stats['dailyStreak'] as int?) ?? 0,
      );

  @override
  Future<void> record(GameResult r, {int stars = 1}) async {
    _stats = {
      ..._stats,
      'games': ((_stats['games'] as int?) ?? 0) + 1,
      'timeMs': ((_stats['timeMs'] as int?) ?? 0) + r.duration.inMilliseconds,
      if (r.mode == GameMode.endless)
        'bestEndless': r.score > ((_stats['bestEndless'] as int?) ?? 0)
            ? r.score
            : _stats['bestEndless'],
    };
    if (r.mode == GameMode.campaign && r.level != null) {
      final key = _k(r.gameId, r.difficulty, r.level!);
      final old = _levels[key];
      _levels[key] = LevelRecord(
        stars: old == null || stars > old.stars ? stars : old.stars,
        bestScore: old == null || r.score > old.bestScore ? r.score : old.bestScore,
        bestMoves: old == null || r.moves < old.bestMoves ? r.moves : old.bestMoves,
        bestTime: old == null || r.duration < old.bestTime ? r.duration : old.bestTime,
      );
      await _store.setJson(
          _levelsKey, _levels.map((k, v) => MapEntry(k, v.toJson())));
    }
    await _store.setJson(_statsKey, _stats);
    notifyListeners();
  }
}
