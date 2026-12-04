import '../../../core/games/game_types.dart';
import '../../../core/scoring/score.dart';

/// Pontuação do Trama (fórmula da seção 10 do planejamento).
///
/// pontos = base × (0,5 + 0,3 × eficiência + 0,2 × velocidade) × combo − 150 × dicas
///
/// * eficiência = jogadas mínimas / jogadas (1 traço por cor é o ideal);
/// * velocidade = tempo de referência / tempo, limitada a 1. Ser rápido vale
///   no máximo 20%, então a pontuação não depende só de velocidade.
class TramaScoring implements ScoringRule {
  const TramaScoring();

  static const base = {
    Difficulty.easy: 100,
    Difficulty.medium: 200,
    Difficulty.hard: 400,
    Difficulty.extreme: 700,
    Difficulty.competitive: 1000,
  };

  /// Tempo de referência: 0,8 s por célula.
  static Duration referenceTime(int cells) => Duration(milliseconds: cells * 800);

  @override
  int score({
    required Difficulty difficulty,
    required int moves,
    required int optimalMoves,
    required Duration duration,
    required Duration referenceTime,
    int hintsUsed = 0,
    double comboMultiplier = 1,
  }) {
    final efficiency = moves <= 0 ? 0.0 : (optimalMoves / moves).clamp(0.0, 1.0);
    final ms = duration.inMilliseconds;
    final speed = ms <= 0 ? 1.0 : (referenceTime.inMilliseconds / ms).clamp(0.0, 1.0);
    final raw = base[difficulty]! * (0.5 + 0.3 * efficiency + 0.2 * speed) * comboMultiplier;
    return (raw - 150 * hintsUsed).round().clamp(0, 1 << 30);
  }

  /// 3 estrelas: um traço por cor. 2: até 50% a mais. 1: concluiu.
  static int stars({required int moves, required int colors}) {
    if (moves <= colors) return 3;
    if (moves <= (colors * 1.5).ceil()) return 2;
    return 1;
  }
}
