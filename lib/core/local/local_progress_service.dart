import 'package:material_ui/material_ui.dart';

import '../games/game_types.dart';
import '../scoring/race_time.dart';
import '../scoring/score.dart';
import '../services/progress_service.dart';
import '../storage/key_value_store.dart';

/// Progresso salvo no aparelho a cada resultado.
class LocalProgressService extends ChangeNotifier implements ProgressService {
  LocalProgressService._(this._store, this._levels, this._stats);

  static const _levelsKey = 'progress.levels.v1';
  static const _statsKey = 'progress.stats.v1';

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
    return LocalProgressService._(store, levels, stats is Map<String, Object?> ? stats : {});
  }

  static String _k(String game, Difficulty d, int level) => '$game/${d.name}/$level';

  @override
  LevelRecord? level(String gameId, Difficulty d, int level) => _levels[_k(gameId, d, level)];

  @override
  int completedStages(String gameId) => _levels.keys.where((k) => k.startsWith('$gameId/')).length;

  @override
  int highestOpenStage(String gameId) {
    var n = 1;
    while (n < trailLength && level(gameId, stageDifficulty(n), stageLevel(n)) != null) {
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
        bestTime: old == null || r.durationMs < old.bestTime.inMilliseconds
            ? msPrecise(r.duration)
            : old.bestTime,
      );
      await _store.setJson(_levelsKey, _levels.map((k, v) => MapEntry(k, v.toJson())));
    }
    await _store.setJson(_statsKey, _stats);
    notifyListeners();
  }
}
