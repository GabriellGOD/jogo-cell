import 'package:material_ui/material_ui.dart';

import '../games/game_types.dart';
import '../scoring/score.dart';

enum LeaderboardPeriod { daily, weekly, monthly, allTime }

/// O que ordena o ranking: mais pontos ou menor tempo.
enum LeaderboardMetric { score, time }

class LeaderboardQuery {
  const LeaderboardQuery({
    required this.period,
    this.gameId,
    this.mode,
    this.difficulty,
    this.variant,
    this.metric = LeaderboardMetric.score,
  });

  final LeaderboardPeriod period;
  final String? gameId;
  final GameMode? mode;
  final Difficulty? difficulty;

  /// Só resultados desta variante (tamanho/regra), quando informada.
  final String? variant;
  final LeaderboardMetric metric;
}

class LeaderboardEntry {
  const LeaderboardEntry({
    required this.rank,
    required this.nickname,
    required this.result,
    required this.isMe,
  });

  final int rank;
  final String nickname;
  final GameResult result;
  final bool isMe;
}

/// Rankings. A versão local lista só os resultados deste aparelho e diz
/// isso na interface (`isOnline == false`). A versão online virá depois,
/// validando replays no servidor.
abstract interface class LeaderboardService implements Listenable {
  bool get isOnline;
  Future<void> submit(GameResult result);
  List<LeaderboardEntry> query(LeaderboardQuery q, {int limit = 50});
}

/// Critério de classificação único e transparente:
/// mais pontos, depois menos jogadas, depois menos tempo, depois quem fez antes.
int compareResults(GameResult a, GameResult b) {
  var c = b.score.compareTo(a.score);
  if (c != 0) return c;
  c = a.moves.compareTo(b.moves);
  if (c != 0) return c;
  c = a.durationMs.compareTo(b.durationMs);
  if (c != 0) return c;
  return a.finishedAt.compareTo(b.finishedAt);
}

/// Ranking de tempo: menos milissegundos, depois menos jogadas, depois
/// mais pontos, depois quem fez antes. Compara só milissegundos inteiros.
int compareTimes(GameResult a, GameResult b) {
  var c = a.durationMs.compareTo(b.durationMs);
  if (c != 0) return c;
  c = a.moves.compareTo(b.moves);
  if (c != 0) return c;
  c = b.score.compareTo(a.score);
  if (c != 0) return c;
  return a.finishedAt.compareTo(b.finishedAt);
}

int Function(GameResult, GameResult) comparatorFor(LeaderboardMetric m) =>
    m == LeaderboardMetric.time ? compareTimes : compareResults;
