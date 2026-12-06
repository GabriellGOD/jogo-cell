import '../games/game_types.dart';

/// Resultado de uma partida, no formato que a plataforma registra.
///
/// Cada jogo calcula seus pontos com a própria regra; a plataforma só guarda.
/// O replay (lista de jogadas) já é previsto aqui para que, quando houver
/// servidor, ele possa reexecutar a partida e validar os pontos.
class GameResult {
  const GameResult({
    required this.gameId,
    required this.mode,
    required this.difficulty,
    required this.score,
    required this.moves,
    required this.duration,
    required this.finishedAt,
    this.level,
    this.seed,
    this.hintsUsed = 0,
    this.replay = const [],
    this.variant,
    this.boosts = const [],
  });

  final String gameId;
  final GameMode mode;
  final Difficulty difficulty;
  final int score;
  final int moves;
  /// Duração medida com relógio monotônico; compare por [durationMs].
  final Duration duration;
  final DateTime finishedAt;

  /// Duração em milissegundos inteiros (o que é guardado e comparado).
  int get durationMs => duration.inMilliseconds;
  final int? level;
  final int? seed;
  final int hintsUsed;
  final List<int> replay;

  /// Tamanho/regra da partida em jogos de pontuação e no modo cubo.
  final String? variant;

  /// Itens especiais e revivers usados ("reveal", "revive:ad",
  /// "revive:diamonds"…). Partidas com itens valem no ranking, com essa
  /// marca, e o servidor confere com o extrato da carteira.
  final List<String> boosts;

  Map<String, Object?> toJson() => {
        'gameId': gameId,
        'mode': mode.name,
        'difficulty': difficulty.name,
        'score': score,
        'moves': moves,
        'durationMs': duration.inMilliseconds,
        'finishedAt': finishedAt.toUtc().toIso8601String(),
        'level': level,
        'seed': seed,
        'hintsUsed': hintsUsed,
        'replay': replay,
        if (variant != null) 'variant': variant,
        if (boosts.isNotEmpty) 'boosts': boosts,
      };

  factory GameResult.fromJson(Map<String, Object?> j) => GameResult(
        gameId: j['gameId'] as String,
        mode: GameMode.values.byName(j['mode'] as String),
        difficulty: Difficulty.values.byName(j['difficulty'] as String),
        score: j['score'] as int,
        moves: j['moves'] as int,
        duration: Duration(milliseconds: j['durationMs'] as int),
        finishedAt: DateTime.parse(j['finishedAt'] as String),
        level: j['level'] as int?,
        seed: j['seed'] as int?,
        hintsUsed: (j['hintsUsed'] as int?) ?? 0,
        replay: ((j['replay'] as List?) ?? const []).cast<int>(),
        variant: j['variant'] as String?,
        boosts: ((j['boosts'] as List?) ?? const []).cast<String>(),
      );
}

/// Regra de pontuação de um jogo. Também será usada pelo servidor.
abstract interface class ScoringRule {
  int score({
    required Difficulty difficulty,
    required int moves,
    required int optimalMoves,
    required Duration duration,
    required Duration referenceTime,
    int hintsUsed,
    double comboMultiplier,
  });
}
