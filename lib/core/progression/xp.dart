/// Experiência (XP) e níveis. Números e motivos em docs/progressao.md.
library;

import 'dart:math';

import '../games/game_types.dart';
import '../rewards/achievements.dart';
import '../rewards/pars.dart';
import '../scoring/score.dart';

/// Nível máximo (patente final "Massivo").
const maxLevel = 200;

/// XP para passar do nível [level] para o seguinte: 100, 120, 140…
int xpForLevel(int level) => 100 + 20 * (level - 1);

/// XP total para chegar ao nível [level] (nível 1 = 0).
int xpToReach(int level) {
  final n = level - 1;
  return 100 * n + 10 * n * (n - 1);
}

/// Nível com [xp] de experiência total.
int levelForXp(int xp) {
  // Resolve 10n² + 90n - xp = 0 e corrige o arredondamento.
  var n = ((-90 + sqrt(8100 + 40.0 * xp)) / 20).floor();
  while (xpToReach(n + 2) <= xp) {
    n++;
  }
  while (n > 0 && xpToReach(n + 1) > xp) {
    n--;
  }
  return min(maxLevel, n + 1);
}

/// Primeira vitória numa fase da trilha, por dificuldade (fácil → massivo).
const stageXp = [10, 14, 20, 28, 40];

/// Fase já vencida antes (repetir não rende quase nada).
const replayXp = 2;

/// Cada estrela acima de 1 dá +15%.
const starBonus = 0.15;

/// Desafio diário de um jogo (o massivo), uma vez por jogo por dia.
const dailyGameXp = 40;

/// Bônus do desafio diário sem dica, item nem reviver.
const dailyPureXp = 10;

/// Partida no infinito ou num jogo de pontuação: 5 + até [scoreXpMax]
/// pela pontuação comparada à de um jogador muito bom (par).
const playBaseXp = 5;
const endlessXpMax = 45;
const scoreXpMax = 35;

/// Conquistas resgatadas: bronze, prata, ouro, diamante; secreta.
const achievementTierXp = [40, 100, 250, 600];
const achievementSecretXp = 150;

int achievementXp(Achievement a) =>
    a.secret ? achievementSecretXp : achievementTierXp[a.tier.index];

/// XP de uma partida concluída. [firstClear]: fase da trilha vencida pela
/// primeira vez; [firstDaily]: primeiro diário deste jogo hoje.
int resultXp(GameResult r, {int stars = 0, bool firstClear = false, bool firstDaily = false}) {
  final helped = r.boosts.isNotEmpty || r.hintsUsed > 0;
  switch (r.mode) {
    case GameMode.campaign:
      if (!firstClear) return replayXp;
      final base = stageXp[r.difficulty.index];
      return (base * (1 + starBonus * max(0, stars - 1))).round();
    case GameMode.daily:
      if (!firstDaily) return 0;
      return dailyGameXp + (helped ? 0 : dailyPureXp);
    case GameMode.endless:
      final par = scorePar(r.gameId, variant: r.variant);
      final ratio = par <= 0 ? 0.0 : min(1.0, r.score / par);
      if (!scoreGameIds.contains(r.gameId)) return playBaseXp + (endlessXpMax * ratio).round();
      // Tabuleiro maior que o do diário vale mais; menor, menos.
      final size = variantSize(r.variant, r.gameId);
      final ref = dailySizes[r.gameId] ?? size;
      final mult = (size / ref).clamp(0.5, 1.5);
      return playBaseXp + (scoreXpMax * ratio * mult).round();
  }
}
