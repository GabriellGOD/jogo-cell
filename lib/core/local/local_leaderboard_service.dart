import 'package:material_ui/material_ui.dart';

import '../scoring/score.dart';
import '../services/identity_service.dart';
import '../services/leaderboard_service.dart';
import '../storage/key_value_store.dart';
import '../time/game_day.dart';

/// "Ranking" offline: os melhores resultados deste aparelho.
///
/// Não inventa outros jogadores. A interface mostra que é um ranking
/// pessoal enquanto não houver servidor.
class LocalLeaderboardService extends ChangeNotifier implements LeaderboardService {
  LocalLeaderboardService._(this._store, this._identity, this._results);

  static const _key = 'leaderboard.local.v1';
  static const maxStored = 500;

  final KeyValueStore _store;
  final IdentityService _identity;
  final List<GameResult> _results;

  /// Relógio injetável para testes de períodos.
  DateTime Function() clock = DateTime.now;

  static LocalLeaderboardService load(KeyValueStore store, IdentityService identity) {
    final raw = store.getJson(_key);
    final results = <GameResult>[];
    if (raw is List) {
      for (final item in raw) {
        if (item is Map<String, Object?>) {
          try {
            results.add(GameResult.fromJson(item));
          } catch (_) {
            /* ignora registro corrompido */
          }
        }
      }
    }
    return LocalLeaderboardService._(store, identity, results);
  }

  @override
  bool get isOnline => false;

  @override
  Future<void> submit(GameResult result) async {
    _results.add(result);
    if (_results.length > maxStored) {
      // Mantém os melhores e os mais recentes.
      _results.sort(compareResults);
      _results.removeRange(maxStored, _results.length);
    }
    await _store.setJson(_key, _results.map((r) => r.toJson()).toList());
    notifyListeners();
  }

  @override
  List<LeaderboardEntry> query(LeaderboardQuery q, {int limit = 50}) {
    final since = periodStart(q.period, clock());
    final filtered =
        _results
            .where(
              (r) =>
                  (q.gameId == null || r.gameId == q.gameId) &&
                  (q.mode == null || r.mode == q.mode) &&
                  (q.difficulty == null || r.difficulty == q.difficulty) &&
                  (q.variant == null || r.variant == q.variant) &&
                  (since == null || !r.finishedAt.isBefore(since)) &&
                  r.hintsUsed == 0,
            ) // partidas com dica não entram em ranking
            .toList()
          ..sort(comparatorFor(q.metric));
    final name = _identity.profile.nickname ?? '—';
    return [
      for (var i = 0; i < filtered.length && i < limit; i++)
        LeaderboardEntry(rank: i + 1, nickname: name, result: filtered[i], isMe: true),
    ];
  }
}

/// Início do período (instante real). Os dias viram à meia-noite de
/// Brasília, como o desafio diário; a semana começa na segunda-feira.
DateTime? periodStart(LeaderboardPeriod p, DateTime now) {
  final u = gameClock(now);
  final day = DateTime.utc(u.year, u.month, u.day);
  final start = switch (p) {
    LeaderboardPeriod.daily => day,
    LeaderboardPeriod.weekly => day.subtract(Duration(days: u.weekday - 1)),
    LeaderboardPeriod.monthly => DateTime.utc(u.year, u.month),
    LeaderboardPeriod.allTime => null,
  };
  return start == null ? null : realInstant(start);
}
