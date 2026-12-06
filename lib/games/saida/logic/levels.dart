import '../../../core/games/game_types.dart';
import '../../../core/random/pcg32.dart';
import 'saida.dart';

/// Vidas por dificuldade (a trilha inteira fica mais exigente).
const _lives = {
  Difficulty.easy: null,
  Difficulty.medium: 5,
  Difficulty.hard: 3,
  Difficulty.extreme: 3,
  Difficulty.competitive: 2,
};

int? saidaLives(Difficulty d) => _lives[d];

/// Curva do Saída: de 4×5 até 14×16, com mais blocos empilhados e
/// giratórios. O tabuleiro sempre começa cheio.
SaidaSpec saidaSpecAt(StagePoint p) {
  final w = (p.lerpInt(4, 13, curve: 0.8) + p.wave).clamp(3, 14);
  return SaidaSpec(
    width: w,
    height: (w + p.shape).clamp(3, 16),
    stackShare: p.lerp(0.05, 0.35),
    rotatingShare: p.t < 0.06 ? 0 : p.lerp(0.04, 0.22),
  );
}

SaidaSpec saidaSpecFor(Difficulty d, double t) => saidaSpecAt(difficultyPoint(d, t));

int saidaCampaignSeed(Difficulty d, int level) =>
    Pcg32(0x53414944 ^ (d.index << 8) ^ level).nextUint32();

int saidaDailySeed(DateTime day, Difficulty d) {
  final u = day.toUtc();
  return Pcg32(u.year * 10000 + u.month * 100 + u.day, 0x5D + d.index).nextUint32();
}

SaidaPuzzle saidaCampaignLevel(Difficulty d, int level) =>
    generateSaida(saidaSpecAt(campaignPoint(d, level)), saidaCampaignSeed(d, level));

SaidaPuzzle saidaDailyFromSeed(int seed, Difficulty d) => generateSaida(saidaSpecFor(d, 0.6), seed);

/// Desafio [index] de uma corrida no infinito; sobe de degrau sozinho.
SaidaPuzzle saidaEndless(int runSeed, int index) =>
    generateSaida(saidaSpecAt(endlessPoint(index)), Pcg32(runSeed, index).nextUint32());

/// Especificação do desafio diário massivo.
const saidaDailySpec = SaidaSpec(width: 15, height: 15, stackShare: 0.25, rotatingShare: 0.15);
const int saidaDailyLives = 3;

SaidaPuzzle saidaDailyMassive(int seed) => generateSaida(saidaDailySpec, seed);
