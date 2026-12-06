import 'dart:math';

/// Tipo da meta do desafio diário dos jogos de pontuação.
enum DailyGoalKind {
  /// Fazer uma peça/bloco de valor [DailyGoal.target].
  tile,

  /// Limpar [DailyGoal.target] linhas.
  lines,
}

/// Meta do desafio diário: chegar a [target] em até [moveLimit] jogadas.
///
/// A meta é calculada por um robô que joga a mesma seed do dia; ele chegou
/// lá em [botMoves] jogadas, então a meta é sempre possível de cumprir.
class DailyGoal {
  const DailyGoal({
    required this.kind,
    required this.target,
    required this.moveLimit,
    required this.botMoves,
  });

  final DailyGoalKind kind;
  final int target;
  final int moveLimit;
  final int botMoves;

  /// Pontos de cumprir a meta (sempre mais que qualquer tentativa sem meta).
  static const doneBase = 1000;

  /// Pontos por jogada que sobrou ao cumprir a meta.
  static const perMoveLeft = 20;

  /// Quanto cada dica tira do bônus de jogadas.
  static const hintCost = 50;

  bool done(int progress) => progress >= target;

  /// Quanto falta, de 0 a 1. Peças que dobram contam por nível (log).
  double fraction(int progress) {
    if (progress <= 0) return 0;
    if (progress >= target) return 1;
    return switch (kind) {
      DailyGoalKind.tile => target <= 1 ? 1 : (log(progress) / log(target)).clamp(0, 1),
      DailyGoalKind.lines => progress / target,
    };
  }

  /// Pontuação do desafio diário.
  ///
  /// - Meta cumprida: 1000 + 20 por jogada que sobrou (cada dica tira 50
  ///   desse bônus, nunca abaixo de 0). Quem cumpre sempre fica na frente.
  /// - Meta não cumprida: até 999, pelo quanto chegou perto.
  ///
  /// Os pontos do jogo (juntar peças, combos) não entram: assim não dá para
  /// "farmar" pontos sem cumprir a meta. Empate: menor tempo.
  int score({required int progress, required int moves, required int hints}) {
    if (done(progress)) {
      final left = max(0, moveLimit - moves);
      return doneBase + max(0, left * perMoveLeft - hints * hintCost);
    }
    return min(doneBase - 1, (fraction(progress) * (doneBase - 1)).floor());
  }
}
